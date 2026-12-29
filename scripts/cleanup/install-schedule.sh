#!/bin/bash

###############################################################################
# 安裝每週清理排程（systemd user timer）
#
# 用法：
#   ./scripts/cleanup/install-schedule.sh               # 安裝：週一 12:00 執行 cleanup-wsl.sh --safe
#   ./scripts/cleanup/install-schedule.sh --uninstall   # 移除
###############################################################################

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_DIR
readonly UNIT_DIR="${HOME}/.config/systemd/user"
readonly NAME="wsl-cleanup"

if [[ ${EUID} -eq 0 ]]; then
    echo "請用一般使用者執行，不要加 sudo" >&2
    exit 1
fi

case "${1:-}" in
    --uninstall)
        systemctl --user disable --now "${NAME}.timer"
        rm -f "${UNIT_DIR}/${NAME}.service" "${UNIT_DIR}/${NAME}.timer"
        systemctl --user daemon-reload
        echo "已移除排程"
        exit 0
        ;;
    "") ;;
    *) echo "用法: $0 [--uninstall]" >&2; exit 1 ;;
esac

mkdir -p "${UNIT_DIR}"

# systemd 不會載入 .bashrc，把目前的 PATH 帶進去才找得到 npm、go 等工具
cat > "${UNIT_DIR}/${NAME}.service" <<UNIT
[Unit]
Description=Weekly WSL disk cleanup

[Service]
Type=oneshot
Environment="PATH=${PATH//%/%%}"
ExecStart=/bin/bash "${SCRIPT_DIR}/cleanup-wsl.sh" --safe
UNIT

cat > "${UNIT_DIR}/${NAME}.timer" <<UNIT
[Unit]
Description=Weekly WSL disk cleanup

[Timer]
OnCalendar=Mon *-*-* 12:00
Persistent=true

[Install]
WantedBy=timers.target
UNIT

systemctl --user daemon-reload
systemctl --user enable --now "${NAME}.timer"
systemctl --user list-timers "${NAME}.timer" --no-pager
