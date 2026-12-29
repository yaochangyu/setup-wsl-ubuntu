#!/bin/bash

###############################################################################
# WSL 磁碟清理腳本
#
# 用法：
#   ./scripts/cleanup/cleanup-wsl.sh           # 預覽：只列出佔用空間，不刪除
#   ./scripts/cleanup/cleanup-wsl.sh --apply   # 實際清理
#   ./scripts/cleanup/cleanup-wsl.sh --safe    # 保守清理（排程用）：保留工具快取與有 tag 的 image
#
# 清理項目：
#   - codebase-memory-mcp 超過 1 天的 *.stage.* 暫存檔（不動正式索引）
#   - 套件快取：apt、npm、npx、pnpm、yarn、uv、pip、go-build、NuGet http-cache
#   - 工具快取：Copilot、Playwright（下次使用需重新下載）
#   - Docker：build cache、沒有任何容器使用的 image（含自己建置的）
#
# 不會動：容器、volume、NuGet global packages、各工具的對話紀錄
#
# 請用一般使用者執行（不要加 sudo），apt 部分會自行呼叫 sudo。
# 清完後若要讓 Windows 拿回空間，仍需壓縮 ext4.vhdx。
###############################################################################

set -uo pipefail

APPLY=false
SAFE=false
case "${1:-}" in
    "") ;;
    --apply) APPLY=true ;;
    --safe) APPLY=true; SAFE=true ;;
    *) echo "用法: $0 [--apply|--safe]" >&2; exit 1 ;;
esac

# 沒有終端機（排程）時，sudo 不能停下來等密碼
SUDO=(sudo)
[[ -t 0 ]] || SUDO=(sudo -n)

if [[ ${EUID} -eq 0 ]]; then
    echo "請用一般使用者執行，不要加 sudo" >&2
    exit 1
fi

readonly CBM_DIR="${HOME}/.cache/codebase-memory-mcp"

has() { command -v "$1" > /dev/null 2>&1; }

used_mb() { df --output=used -BM / | tail -1 | tr -dc '0-9'; }

size_of() {
    local s
    s=$(du -sh "$1" 2> /dev/null | cut -f1)
    echo "${s:-0}"
}

stage_files() {
    [[ -d "${CBM_DIR}" ]] && find "${CBM_DIR}" -maxdepth 1 -type f -name '*.stage.*' -mtime +0 "$@"
}

preview() {
    echo "=== 預覽（不刪除任何東西） ==="
    stage_files -printf '%s\n' | awk '{n++; s+=$1} END {printf "索引暫存檔: %d 個, %.1f GiB\n", n, s/1073741824}'
    local p
    for p in /var/cache/apt "${HOME}/.npm/_cacache" "${HOME}/.npm/_npx" \
        "${HOME}/.local/share/pnpm" "${HOME}/.cache/yarn" "${HOME}/.cache/uv" \
        "${HOME}/.cache/pip" "${HOME}/.cache/go-build" "${HOME}/.local/share/NuGet/http-cache" \
        "${HOME}/.cache/copilot" "${HOME}/.cache/ms-playwright"; do
        printf '%-8s %s\n' "$(size_of "$p")" "$p"
    done
    has docker && docker system df
    echo
    echo "確認後執行: $0 --apply"
}

clean() {
    local before
    before=$(used_mb)

    echo "--- 索引暫存檔"
    stage_files -delete

    echo "--- 套件快取"
    if pgrep -f "${HOME}/.npm/_npx" > /dev/null; then
        echo "有程序正在使用 npx 快取，略過"
    else
        rm -rf "${HOME}/.npm/_npx"
    fi
    has npm && npm cache clean --force > /dev/null 2>&1
    has pnpm && pnpm store prune
    has yarn && yarn cache clean
    has uv && uv cache prune
    has pip && pip cache purge
    has go && go clean -cache
    has dotnet && dotnet nuget locals http-cache --clear
    if has apt-get; then
        "${SUDO[@]}" apt-get clean
        [[ "${SAFE}" == "true" ]] || "${SUDO[@]}" apt-get autoremove -y
    fi

    if [[ "${SAFE}" != "true" ]]; then
        echo "--- 工具快取"
        rm -rf "${HOME}/.cache/copilot" "${HOME}/.cache/ms-playwright"
    fi

    if has docker; then
        echo "--- Docker"
        docker builder prune -f
        if [[ "${SAFE}" == "true" ]]; then
            docker image prune -f
        else
            docker image prune -a -f
        fi
    fi

    "${SUDO[@]}" fstrim /

    echo
    echo "WSL 已用空間: ${before} MB -> $(used_mb) MB"
}

if [[ "${APPLY}" == "true" ]]; then
    clean
else
    preview
fi
