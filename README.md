# WSL2 Linux 開發環境自動設置

一鍵安裝 WSL2 + Linux 發行版完整開發環境，支援 Ubuntu，適用於 .NET、前端、全端、DevOps 等多種開發場景。

## 功能特色

✅ **自動化安裝** - PowerShell 和 Bash 腳本全自動安裝
✅ **模組化設計** - 每個工具獨立模組，易於維護
✅ **冪等執行** - 已安裝的工具自動跳過，配置步驟每次更新
✅ **完整日誌** - 詳細的安裝日誌與錯誤追蹤
✅ **代理設定** - 支援企業環境代理配置
✅ **自動驗證** - 安裝後自動驗證所有工具

## 系統需求

### Windows 環境
- Windows 10 版本 1903 或更高（Build 18362+）
- Windows 11（所有版本）
- 至少 10GB 可用磁碟空間
- 網路連線

### 硬體需求
- 支援虛擬化的 CPU（Intel VT-x 或 AMD-V）
- 建議 8GB 以上記憶體

## 快速開始

### 取得專案腳本

你可以選擇「下載 ZIP 免安裝 Git」或使用「Git Clone」：

#### 方法 A：免 Git 下載（推薦，適合全新乾淨環境）

以 PowerShell 執行以下命令，自動下載並解壓縮至 `<存放位置>\setup-wsl-ubuntu`。預設為使用者資料夾下的 `lab`，可自行修改 `$targetDir`：

```powershell
$targetDir = Join-Path $HOME "lab"
if (-not (Test-Path $targetDir)) { New-Item -ItemType Directory -Path $targetDir -Force | Out-Null }
$zipPath = "$targetDir\setup-wsl-ubuntu.zip"
Invoke-WebRequest -Uri "https://github.com/yaochangyu/setup-wsl-ubuntu/archive/refs/heads/main.zip" -OutFile $zipPath
Expand-Archive -Path $zipPath -DestinationPath $targetDir -Force
Rename-Item -Path "$targetDir\setup-wsl-ubuntu-main" -NewName "setup-wsl-ubuntu" -Force -ErrorAction SilentlyContinue
Remove-Item -Path $zipPath -Force
cd "$targetDir\setup-wsl-ubuntu"
```

#### 方法 B：使用 Git Clone

```powershell
cd <存放專案的資料夾>
git clone https://github.com/yaochangyu/setup-wsl-ubuntu.git
cd setup-wsl-ubuntu
```

---

### 推薦流程

你可以選擇**一鍵安裝**或**分步安裝**：

#### 方式一：一鍵安裝（最簡單）

以**系統管理員身分**開啟 PowerShell，執行：

```powershell
cd <專案資料夾>
.\setup-wsl2.ps1
```

腳本會自動先執行 `setup-wsl2-features.ps1` 啟用 WSL 功能並安裝核心套件，接著自動接續 `setup-ubuntu.ps1` 安裝 Ubuntu 並配置所有開發工具。

---

#### 方式二：分步安裝

1. 先用 `setup-wsl2-features.ps1` 啟用 WSL2 功能
2. 再用 `setup-ubuntu.ps1` 安裝 Ubuntu，並自動接續安裝開發工具

只有在開發工具安裝中斷，或你想單獨重跑工具安裝時，才需要另外執行 `install-linux-tools.ps1` 或 `install-linux-tools.sh`。

### 步驟 1：啟用 WSL2 功能（需要管理員）

以**系統管理員身分**開啟 PowerShell，執行：

```powershell
cd <專案資料夾>
.\setup-wsl2-features.ps1
```

> 完成後可能需要**重新啟動電腦**。

### 步驟 2：安裝 Linux 發行版

重新啟動後，開啟 PowerShell（不需要管理員），執行：

```powershell
cd <專案資料夾>
.\setup-ubuntu.ps1
```

預設安裝 Ubuntu 24.04。執行時若未透過參數或 `.env` 提供帳號與密碼，會**互動詢問**使用者名稱與密碼（密碼需輸入兩次確認，至少 8 個字元），不會使用預設帳號。

`setup-ubuntu.ps1` 完成 Ubuntu 安裝後，若同目錄存在 `install-linux-tools.ps1`，會自動接續安裝開發工具，因此多數情況不需要再手動執行下一步。

安裝開發工具前，`setup-ubuntu.ps1` 會先以 `update.sh --apt-only` 更新 Ubuntu 的 apt 套件（`apt-get update`、`upgrade`、`autoremove`），讓後續工具以最新的系統套件安裝。此步驟失敗只會記錄警告，不會中止安裝；如要略過，加上 `-SkipUpdate`。

如需直接指定：

```powershell
# 指定版本號（安裝 Ubuntu-24.04）
.\setup-ubuntu.ps1 -UbuntuVersion 24.04 -WslUsername myuser -WslPassword mypassword

# 直接執行：使用預設版本 24.04
.\setup-ubuntu.ps1

# 或透過 .env 檔案設定（詳見「環境設定檔」章節）
```

### 步驟 3：單獨執行或重跑開發工具安裝（可選）

適用情境：

- 前一次工具安裝中斷
- 只想重跑開發工具安裝，不重裝 Ubuntu
- 想直接從 WSL 內執行 Linux 安裝腳本

#### 方法 A：使用 PowerShell

```powershell
.\install-linux-tools.ps1
```

#### 方法 B：在 WSL 內直接執行

開啟 Linux（從開始功能表或執行 `wsl`），然後執行：

```bash
cd "$(wslpath '<專案資料夾的 Windows 路徑>')"
sudo ./install-linux-tools.sh
```

## 環境設定檔

本專案統一以 `.env` 檔案作為所有設定的主要來源（包含帳號、密碼、時區、代理、Docker 與各語言版本等），避免直接寫在命令列：

```bash
cp .env.example .env
```

編輯 `.env`（各項參數皆附有詳細說明）：

```ini
# WSL 使用者帳號
WSL_USERNAME=your_username
WSL_PASSWORD=your_password
```

> [!NOTE]
> - `.env` 已加入 `.gitignore`，不會被納入版控。
> - 舊有的 `config.sh` / `config.example.sh` 形式已淘汰（Deprecated），腳本仍提供相容回退讀取，但建議統一使用 `.env`。

## 已安裝的工具

### 基礎工具
- ✅ build-essential, gcc, g++, make, cmake
- ✅ curl, wget, git, vim, nano
- ✅ 壓縮工具（zip, tar, gzip 等）

### 開發環境
- ✅ **Docker Engine** - 容器化平台
- ✅ **.NET SDK** - 5.0, 6.0, 7.0, 8.0, 9.0, 10.0
- ✅ **Node.js** - LTS 版本 + nvm
- ✅ **Python** - 3.12 + pyenv
- ✅ **Go** - 最新穩定版（動態抓取）
- ✅ **Rust** - 最新穩定版

### 資料庫工具
- ✅ PostgreSQL 客戶端
- ✅ MSSQL 客戶端 (sqlcmd)

### DevOps 工具
- ✅ kubectl - Kubernetes CLI
- ✅ Helm - Kubernetes 套件管理
- ✅ Terraform - 基礎設施即程式碼
- ✅ Azure CLI - Azure 命令列工具

### AI CLI 工具
- ✅ **Claude Code** - Anthropic CLI（原生安裝器）
- ✅ **Codex CLI** - OpenAI CLI
- ✅ **Antigravity CLI**（`agy`）- Google 的命令列工具，取代已過時的 Gemini CLI；若舊版 `@google/gemini-cli` 存在，安裝時會自動移除
- ✅ **GitHub Copilot CLI** - GitHub AI 助手
- ✅ **OpenCode**（`opencode`）- 開源終端 AI 編碼代理
- ✅ **Hermes Agent**（`hermes`）- Nous Research 的 AI 代理（安裝時以 `--non-interactive` 執行，不會觸發 setup wizard；之後可手動執行 `hermes setup`）

### CLI 工具
- ✅ jq, yq - JSON/YAML 處理
- ✅ bat - 增強的 cat（`alias cat='bat'`）
- ✅ ripgrep - 快速搜尋
- ✅ fzf - 模糊搜尋
- ✅ glab - GitLab CLI
- ✅ htop - 系統監控
- ✅ tmux - 終端多工
- ✅ zsh + oh-my-zsh - 強化 Shell
- ✅ Starship - 華麗的 Bash 提示符號（catppuccin-powerline 主題）
- ✅ better-rm - 更安全的 rm（刪除前移至垃圾桶）

#### 現代替代工具
- ✅ **eza** - ls 替代品，支援 icon 與 git 狀態（`alias ls/ll/la/lt`）
- ✅ **zoxide** - 智慧 cd 替代品（`z` 指令）
- ✅ **tldr** (tlrc) - man 替代品，顯示實用範例（`alias man='tldr'`）
- ✅ **glow** - 終端 Markdown 閱讀器
- ✅ **lazygit** - 終端 Git TUI 介面
- ✅ **yazi** - 終端檔案瀏覽器
- ✅ **chafa** - 終端圖片瀏覽
- ✅ **pass** - Unix 標準密碼管理工具（僅安裝套件；需手動執行 `gpg --full-generate-key && pass init <GPG 金鑰 ID>` 初始化）

> 備註：`yq` 目前維持使用 `mikefarah/yq` 官方 binary，不使用 Ubuntu apt 的 `yq`。原因是 apt 版 `yq` 屬於另一套 `jq wrapper` 實作，和本專案原本預期的工具不同；`fzf` 也維持使用 GitHub 版本，因為 apt 版曾驗證不支援目前 Bash 整合用到的 `fzf --bash`。

### 額外工具（scripts/extra-tools.sh）
- ✅ **gh** - GitHub CLI（安裝後需執行 `gh auth login`）
- ✅ **AWS CLI v2** - 官方安裝包（安裝後需執行 `aws configure`）
- ✅ **Google Cloud CLI（gcloud）** - 官方 apt 來源（安裝後需執行 `gcloud init`）
- ✅ **uv** - Python 套件與專案管理工具
- ✅ **vifm** - 終端機檔案管理器
- ✅ **gcx** - Grafana 命令列工具（安裝後需設定 Grafana 連線）
- ✅ **dbx-cli** - 資料庫命令列工具（npm）
- ✅ **Scrapling** - 自適應爬蟲框架（`uv tool` 安裝，並執行 `scrapling install` 下載瀏覽器元件）
- ✅ **crawl4ai** - RAG 語料爬蟲（`uv tool` 安裝，並執行 `crawl4ai-setup`）
- ✅ **browser-use** - 瀏覽器自動化代理（`uv tool` 安裝，需設定 LLM API key）
- ✅ **agent-browser**、**@googleworkspace/cli（gws）**、**notebooklm-cli（nlm-cli）**、**open-browser-use（obu）**、**chrome-devtools-mcp**、**@jackwener/opencli（opencli）**、**@hackmd/hackmd-cli（hackmd-cli）**、**uipro-cli（uipro）** - npm 全域工具

> Python 工具以 `uv tool` 各自隔離安裝，不影響其他專案。需要登入、token 或 API key 的工具，安裝結束時會列出仍需手動完成的步驟。

### 使用者環境
- ✅ ~/.profile - WINDOWS_USERNAME、JQ_COLORS、EDITOR、GPG_TTY
- ✅ ~/.bashrc - Bash 補全設定、Starship 初始化、現代 CLI alias
- ✅ SSH 金鑰（RSA 4096）自動產生
- ✅ ~/projects 工作目錄建立

## 進階使用

### 選擇發行版

```powershell
# 預設安裝 Ubuntu 24.04
.\setup-ubuntu.ps1

# 直接指定版本
.\setup-ubuntu.ps1 -UbuntuVersion 24.04
```

### 使用代理

```powershell
# 推薦：從頭執行 Ubuntu 安裝，並在完成後自動接續安裝開發工具
.\setup-ubuntu.ps1 -Proxy http://proxy.example.com:8080

# 僅重跑開發工具安裝
.\install-linux-tools.ps1 -Proxy http://proxy.example.com:8080
```

```bash
# WSL 內
sudo ./install-linux-tools.sh --proxy http://proxy.example.com:8080
```

## 命令列選項

### setup-wsl2.ps1（一鍵入口，需系統管理員）

```
參數:
  -DistroName <名稱>      發行版完整名稱（例: Ubuntu-24.04），預設 Ubuntu-24.04
  -WslUsername <名稱>     WSL 使用者名稱（未指定時互動輸入）
  -WslPassword <密碼>     WSL 使用者密碼（未指定時互動輸入；不會寫入日誌）
  -LogPath <路徑>         日誌目錄，預設為專案目錄下的 logs
```

### setup-ubuntu.ps1

```
參數:
  -UbuntuVersion <版號>   Ubuntu 版本號（例: 24.04、22.04）
                          不指定則使用預設值 24.04
  -WslUsername <名稱>     WSL 使用者名稱（未指定時互動輸入，無預設值）
  -WslPassword <密碼>     WSL 使用者密碼（未指定時互動輸入，無預設值；不會寫入日誌）
  -Proxy <url>            設定代理伺服器
  -SkipVerify             跳過安裝驗證
  -SkipUpdate             跳過安裝前的 Ubuntu apt 套件更新
```

### install-linux-tools.ps1

```
參數:
  -UbuntuVersion <版號>   Ubuntu 版本號（例: 24.04、22.04）
                          優先順序：參數 > .env UBUNTU_VERSION > 24.04
  -WslUsername <名稱>     WSL 使用者名稱（未指定時互動輸入，無預設值）
  -Proxy <url>            設定代理伺服器
  -SkipVerify             跳過安裝驗證
```

### install-linux-tools.sh

```
選項:
  --proxy <url>      設定代理伺服器
  --skip-verify      跳過安裝驗證
  --help             顯示說明訊息
```

### update.sh（WSL 內執行）

```
選項:
  --apt-only         只更新 apt 系統套件（安裝流程使用）
  --skip-apt         跳過 apt，只更新使用者層級工具
  --help             顯示說明訊息
```

### update-wsl2.ps1（Windows 端執行）

```
參數:
  -DistroName <名稱>     目標發行版（預設依 .env UBUNTU_VERSION 推算）
  -WslUsername <名稱>    要更新的 WSL 使用者（未指定時讀 .env WSL_USERNAME，仍無則互動輸入，無預設值）
  -SkipWslUpdate         不執行 wsl --update
  -SkipApt               傳給 update.sh，跳過 apt 更新
```

### verify.sh（WSL 內執行）

```
選項:
  --fix              檢查後自動重裝失敗項目（需 sudo）
```

## 版本控制

各工具版本可透過環境變數指定，未設定時自動取得最新版本：

| 環境變數 | 預設值 | 說明 |
|---------|--------|------|
| `DOTNET_VERSIONS` | `5.0 6.0 7.0 8.0 9.0 10.0` | .NET SDK 版本（空白分隔） |
| `NVM_VERSION` | 自動取得最新版 | nvm 版本（例: `v0.40.4`） |
| `PYTHON_VERSION` | `3.12` | pyenv 安裝的 Python 版本 |
| `GO_VERSION` | 自動取得最新版 | Go 版本（例: `1.26.1`） |

```bash
# 範例：指定特定版本
sudo GO_VERSION=1.23.0 PYTHON_VERSION=3.11 ./install-linux-tools.sh
```

## 日誌與除錯

### 日誌位置

- **發行版安裝日誌**: `logs/ubuntu-setup-YYYYMMDD-HHMMSS.log`
- **Linux 工具日誌（PS1）**: `logs/linux-tools-YYYYMMDD-HHMMSS.log`
- **Linux 工具日誌（sh）**: `logs/install-YYYYMMDD-HHMMSS.log`
- **驗證日誌**: `logs/verify-YYYYMMDD-HHMMSS.log`
- **卸載日誌**: `logs/uninstall-YYYYMMDD-HHMMSS.log`
- **更新日誌**: `logs/update-YYYYMMDD-HHMMSS.log`（由 Windows 端以 stdin 執行時，寫在 WSL 使用者的 `~/.local/state/setup-wsl-ubuntu/logs/`）

### 查看日誌

```bash
# 查看最新日誌
tail -f logs/install-*.log

# 搜尋錯誤訊息
grep -i error logs/install-*.log
```

## 故障排除

### WSL2 安裝問題

**問題：** 虛擬化未啟用
**解決：** 在 BIOS/UEFI 中啟用 Intel VT-x 或 AMD-V

**問題：** Windows 版本過舊
**解決：** 更新 Windows 到 1903 或更高版本

**問題：** 無法啟動 WSL
**解決：** 執行 `wsl --update` 更新 WSL 核心

### Docker 問題

**問題：** Docker 命令無權限
**解決：**
```bash
# 重新登入或執行
newgrp docker

# 或重新啟動 WSL
wsl --shutdown
wsl
```

**問題：** Docker 服務未啟動
**解決：**
```bash
sudo service docker start
```

### WSL interop 問題

**問題：** 執行 Windows 程式（如 `code .`）出現 `Exec format error`
**解決：** `/etc/wsl.conf` 缺少 `[interop]` 設定，手動加入後重啟 WSL：
```bash
sudo tee -a /etc/wsl.conf <<'EOF'

[interop]
enabled=true
appendWindowsPath=true
EOF
```
```powershell
# Windows PowerShell
wsl --shutdown
wsl
```

### 其他問題

**問題：** 套件下載失敗
**解決：** 檢查網路連線或使用代理設定

**問題：** 磁碟空間不足
**解決：** 清理不需要的檔案或擴充磁碟空間

**問題：** AI CLI 安裝停在某一項（例如 Hermes Agent）很久沒有輸出
**解決：** 原生安裝器的輸出會同時顯示在畫面與日誌。先查看最新的 `logs/install-*.log` 最後幾行確認停在哪裡。失敗的項目可用 `sudo ./verify.sh --fix` 單獨重裝。

**問題：** 安裝完成後提示使用預設密碼
**解決：** 安裝時會要求輸入密碼，不會使用預設值。若要更換，登入後以 `passwd` 修改。日誌不會記錄密碼。

**問題：** 安裝前的 apt 更新失敗
**解決：** 更新失敗只會記錄警告並繼續安裝，檢查網路後可用 `sudo ./update.sh --apt-only` 重試；或以 `-SkipUpdate` 略過此步驟。

## 磁碟清理

WSL 與 Windows 各有一支清理腳本，預設只預覽，加上參數才會刪除。

```bash
# WSL 內，用一般使用者執行（不要加 sudo）
./scripts/cleanup/cleanup-wsl.sh            # 預覽
./scripts/cleanup/cleanup-wsl.sh --apply    # 實際清理
./scripts/cleanup/cleanup-wsl.sh --safe     # 保守清理：保留 Copilot／Playwright 快取與有 tag 的 image，不做 apt autoremove
```

每週自動執行（systemd user timer，週一 12:00 跑 `--safe`，錯過的時間會在下次啟動 WSL 後補跑）：

```bash
./scripts/cleanup/install-schedule.sh               # 安裝
./scripts/cleanup/install-schedule.sh --uninstall   # 移除
journalctl --user -u wsl-cleanup.service            # 查看執行紀錄
```

排程記錄的是安裝當下的腳本路徑與 `PATH`，搬移 repo 或升級 Node.js 版本後請重新安裝。apt 清理與 `fstrim` 需要免密碼 sudo，否則這兩步會略過。

```powershell
# Windows PowerShell
.\scripts\cleanup\cleanup-windows.ps1            # 預覽
.\scripts\cleanup\cleanup-windows.ps1 -Apply     # 實際清理（-Days 可調整 Temp 保留天數，預設 3）
```

| 腳本 | 清理項目 |
|---|---|
| `cleanup-wsl.sh` | codebase-memory-mcp 的 `*.stage.*` 暫存檔、套件快取、Copilot／Playwright 快取、Docker build cache 與沒有容器使用的 image |
| `cleanup-windows.ps1` | `%TEMP%` 的舊內容、Scoop 下載快取與舊版本 |

注意：
- 刪除後無法復原。沒有容器使用的 image 包含自己建置的。
- 容器與 volume 不會被刪。
- WSL 清完後，Windows 不會自動拿回空間，需另外壓縮虛擬磁碟（`ext4.vhdx`）。
- 清理腳本放在 `scripts/cleanup/` 子資料夾：`scripts/*.sh` 會被安裝與驗證腳本自動載入。

## 卸載

如需移除已安裝的工具：

```bash
sudo ./uninstall.sh
```

除了基礎開發工具與 AI CLI，也會移除額外工具：gh、AWS CLI、Google Cloud CLI、vifm、gcx、uv 與 uv tool 安裝的 Python 工具（Scrapling、crawl4ai、browser-use），以及額外 npm 工具。

**警告：** 此操作會移除所有已安裝的開發工具，請謹慎使用。

## 更新開發環境

兩種方式，依需求選擇：

```bash
# 在 WSL 內執行（需要 sudo 以更新 apt）
sudo ./update.sh               # 更新 apt、npm（codex、copilot 與已安裝的額外 npm 工具）、Rust、pyenv、Claude Code、OpenCode、uv 與 uv tool 工具、AWS CLI
sudo ./update.sh --apt-only    # 只更新 apt 系統套件
sudo ./update.sh --skip-apt    # 跳過 apt，只更新使用者層級工具
```

```powershell
# 在 Windows 端執行：先 wsl --update 更新 WSL 本體，再呼叫 update.sh（使用 .env 的 WSL 使用者）
.\update-wsl2.ps1
.\update-wsl2.ps1 -SkipWslUpdate -SkipApt
```

> 目前沒有已知自動更新指令的工具會被略過：Antigravity（`agy`）、Hermes Agent、gcx。gh、vifm、Google Cloud CLI 由 apt 更新。

## 驗證安裝

使用內建的驗證腳本，一次檢查所有工具安裝狀態：

```bash
# 檢查所有工具
./verify.sh

# 檢查並自動重裝失敗項目
sudo ./verify.sh --fix
```

輸出範例：

```
── 系統工具 ──
  ✓ git
  ✓ curl
  ...

── AI CLI 工具 ──
  ✓ claude
  ✓ codex
  ✓ agy
  ✓ copilot
  ✓ opencode
  ✓ hermes

========================================
驗證結果
========================================

  通過: 42
  失敗: 0

所有工具皆已正確安裝！
```

## 環境清理與重置

如果你需要**重新測試安裝流程**或**徹底清除已安裝的環境**，可以使用專案提供的清理工具。

### Windows 端一鍵清理 (`uninstall-wsl2.ps1`)

[uninstall-wsl2.ps1](./uninstall-wsl2.ps1) 專為 Windows 端設計，可一鍵註銷發行版、清理虛擬硬碟與 Docker Context，並支援將 WSL 徹底回復為未安裝狀態：

#### 核心功能
* **註銷並刪除發行版**：執行 `wsl --unregister`，立即刪除對應的 `.vhdx` 虛擬磁碟並釋放硬碟空間。
* **清理 Docker Context**：自動移除 Windows 端對應的 Docker endpoint context 設定。
* **徹底回復未安裝狀態（可選）**：透過 `winget` 解除安裝 `Microsoft.WSL` 套件本體。
* **歷史日誌清理（可選）**：一鍵清空 `logs/` 目錄下的測試日誌。

#### 參數說明

| 參數 | 類型 | 說明 | 預設值 |
| :--- | :--- | :--- | :--- |
| `-DistroName` | 字串 | 欲移除的發行版名稱 | 讀取 `.env` 或 `Ubuntu-24.04` |
| `-RemoveWslPackage` | Switch | 是否連同解除安裝 Windows 的 `Microsoft.WSL` 核心套件本體 | 否（保留 WSL 平台） |
| `-RemoveLogs` | Switch | 是否清空 `logs\` 目錄下的歷史 `.log` 檔案 | 否 |
| `-Force` | Switch | 跳過互動式安全確認提示（輸入 YES），直接執行清理 | 否 |
| `-LogPath` | 字串 | 自訂日誌存放目錄 | `.\logs` |

#### 使用範例

```powershell
# 1. 基本移除（互動式確認後移除 Ubuntu-24.04 與 Docker context）
.\uninstall-wsl2.ps1

# 2. 指定發行版名稱移除
.\uninstall-wsl2.ps1 -DistroName Ubuntu-22.04

# 3. 徹底重置（移除 Ubuntu、WSL 核心套件本體與日誌，跳過確認）
.\uninstall-wsl2.ps1 -RemoveWslPackage -RemoveLogs -Force
```

---

### 端到端乾淨重測工作流（砍掉重來驗證）

此流程特別適合在修改專案腳本後，檢驗自動化腳本是否具備**「從零到有一鍵自動完成」**的端到端（End-to-End）穩定性：

#### 步驟 1：執行一鍵徹底清理
以**系統管理員身分**在 PowerShell 執行：
```powershell
.\uninstall-wsl2.ps1 -RemoveWslPackage -RemoveLogs -Force
```
*執行後，發行版虛擬硬碟、Docker Context、WSL 套件本體與舊日誌將全部清除，回復至全新乾淨狀態。*

#### 步驟 2：執行一鍵端到端全新安裝
清理完成後，在系統管理員 PowerShell 中執行一鍵入口腳本：
```powershell
.\setup-wsl2.ps1
```
腳本將依序自動完成並驗證以下所有項目：
1. **WSL2 Windows 功能與核心套件安裝**（自動相容 Windows 11 與核心隔離/Hypervisor 環境）。
2. **Ubuntu 發行版下載與註冊**。
3. **使用者帳號建立與系統設定**（以安裝時輸入或 `.env` 指定的使用者為預設使用者，並設定 `/etc/wsl.conf`）。
4. **開發工具全自動安裝**（Docker、.NET、Node.js、Python、Go、Rust、DevOps 與 CLI 工具）。
5. **Windows Docker Context 建立**。
6. **乾淨無偏斜的終端日誌排版**。

---

### Linux 端工具卸載 (`uninstall.sh`)

若保留 Ubuntu 系統，僅需在 Linux 內部卸載所有開發工具與開發套件，可直接在 WSL 終端執行：

```bash
sudo ./uninstall.sh
```

## 檔案結構

```
setup-wsl-ubuntu/
├── setup-wsl2.ps1              # WSL2 + Ubuntu 一鍵安裝總入口（需管理員）
├── setup-wsl2-features.ps1     # 步驟 1：啟用 WSL2 Windows 功能（需管理員）
├── setup-ubuntu.ps1            # 步驟 2：安裝 Ubuntu + 建立使用者，完成後自動接續安裝工具
├── install-linux-tools.ps1     # 開發工具安裝入口（可由 setup-ubuntu 自動呼叫，也可手動重跑）
├── install-linux-tools.sh      # 步驟 3：在 Linux 內執行的開發工具安裝腳本
├── prepare-offline-packages.sh # 離線套件準備（供無網路環境使用）
├── uninstall-wsl2.ps1          # Windows 端一鍵清理 / 移除 WSL2 環境（支援徹底重置）
├── uninstall.sh                # 在 Linux 內卸載所有已安裝的開發工具
├── verify.sh                   # 工具安裝驗證（支援 --fix 自動重裝）
├── update.sh                   # 更新 apt 與開發工具（WSL 內執行，支援 --apt-only）
├── update-wsl2.ps1             # Windows 端更新入口（wsl --update + 呼叫 update.sh）
├── config.example.sh           # [已淘汰/過渡] 配置檔範例（請改用 .env.example）
├── .env.example                # 環境設定範本（複製為 .env 後填入實際值）
├── .gitattributes              # 行尾設定（確保 .sh 使用 LF、.ps1 使用 CRLF）
├── README.md                   # 本文檔
├── tree.md                     # 專案結構
├── logs/                       # 安裝日誌
└── scripts/                    # 模組化腳本
    ├── common.sh               # 基礎系統、Bash 環境、CLI 工具、AI CLI 工具
    ├── docker.sh               # Docker 安裝
    ├── dotnet.sh               # .NET SDK 安裝
    ├── nodejs.sh               # Node.js + nvm 安裝
    ├── python.sh               # Python + pyenv 安裝
    ├── go.sh                   # Go 安裝
    ├── rust.sh                 # Rust 安裝
    ├── vscode.sh               # VS Code Server
    ├── vscode-troubleshoot.sh  # VS Code Server 故障排除
    ├── vim.sh                  # Vim 配置
    ├── database.sh             # 資料庫工具（psql, sqlcmd）
    ├── devops.sh               # DevOps 工具（kubectl, helm, terraform, az）
    ├── extra-tools.sh          # 額外工具（gh、awscli、gcloud、uv、Scrapling、npm AI 工具等，依選擇納入）
    └── cleanup/                # 磁碟清理（手動執行，不會被安裝腳本載入）
        ├── cleanup-wsl.sh      # WSL 端清理
        ├── install-schedule.sh # 安裝每週清理排程
        └── cleanup-windows.ps1 # Windows 端清理
```

## 常見問題 (FAQ)

### Q: 需要多少時間完成安裝？
A: 視網路速度而定，通常 15-30 分鐘。

### Q: 可以選擇性安裝某些工具嗎？
A: 可以，請修改 `install-linux-tools.sh` 中需要的模組。

### Q: 支援哪些 Linux 發行版？
A: 支援 Ubuntu（預設安裝 Ubuntu 24.04）。開發工具安裝腳本以 Ubuntu/Debian 系為主。

### Q: 重複執行腳本會怎樣？
A: 安全，腳本設計為冪等執行。已安裝的工具會自動跳過，但配置步驟（如 Docker daemon 設定、daemon.json、使用者群組、npm 全域套件）每次都會重新套用，確保設定是最新的。

### Q: 如何更新已安裝的工具？
A: 使用 `sudo ./update.sh`（WSL 內）或 `.\update-wsl2.ps1`（Windows 端）一次更新，詳見「更新開發環境」章節。

### Q: 可以在實體 Linux 上使用嗎？
A: 可以，`install-linux-tools.sh` 可在任何 Ubuntu/Debian 系統上執行。

## 貢獻

歡迎提交 Issue 或 Pull Request！

## 授權

MIT License

## 參考資料

- [WSL 官方文檔](https://docs.microsoft.com/zh-tw/windows/wsl/)
- [Docker 官方文檔](https://docs.docker.com/)
- [.NET 官方文檔](https://docs.microsoft.com/zh-tw/dotnet/)

## 作者

開發環境自動化專案

---

**最後更新：** 2026-05-05
