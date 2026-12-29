<#
.SYNOPSIS
    清理 Windows 端常見的磁碟垃圾。

.DESCRIPTION
    - %TEMP% 內超過指定天數沒有變動的內容（直接刪除，不進資源回收筒）
    - Scoop 下載快取與舊版本
    預設只預覽，加上 -Apply 才會實際刪除。

.EXAMPLE
    .\scripts\cleanup\cleanup-windows.ps1
    .\scripts\cleanup\cleanup-windows.ps1 -Apply
    .\scripts\cleanup\cleanup-windows.ps1 -Apply -Days 7
#>
param(
    [switch]$Apply,
    [ValidateRange(1, 365)]
    [int]$Days = 3
)

$ErrorActionPreference = 'SilentlyContinue'

function Get-FreeGB { [math]::Round((Get-PSDrive C).Free / 1GB, 1) }

$installers = Get-Process devenv, setup, vs_installer*, vs_setup*
if ($installers) {
    Write-Host "偵測到安裝程式或 Visual Studio 執行中，請先關閉：$(($installers.ProcessName | Sort-Object -Unique) -join ', ')"
    exit 1
}

$temp = $env:TEMP
$cutoff = (Get-Date).AddDays(-$Days)
$targets = @()
$bytes = [long]0

foreach ($item in Get-ChildItem -LiteralPath $temp -Force) {
    # 不跟進連結點，避免刪到 Temp 以外的資料
    if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
    if ($item.LastWriteTime -gt $cutoff) { continue }

    if ($item.PSIsContainer) {
        $files = @(Get-ChildItem -LiteralPath $item.FullName -Recurse -File -Force)
        if ($files | Where-Object { $_.LastWriteTime -gt $cutoff }) { continue }
        $bytes += [long]($files | Measure-Object Length -Sum).Sum
    }
    else {
        $bytes += $item.Length
    }
    $targets += $item
}

Write-Host ("C: 可用 {0} GB" -f (Get-FreeGB))
Write-Host ("Temp 超過 {0} 天：{1} 項，約 {2:N1} GB" -f $Days, $targets.Count, ($bytes / 1GB))

if (-not $Apply) {
    if (Get-Command scoop) { Write-Host "Scoop 快取與舊版本會一併清理" }
    Write-Host "目前是預覽，確認後加上 -Apply"
    exit 0
}

$locked = 0
foreach ($item in $targets) {
    if ($item.PSIsContainer) {
        # rd 不會跟進資料夾內的 junction
        cmd /c rd /s /q "$($item.FullName)" 2>$null
    }
    else {
        Remove-Item -LiteralPath $item.FullName -Force
    }
    if (Test-Path -LiteralPath $item.FullName) { $locked++ }
}
Write-Host ("Temp 已刪除 {0} 項，{1} 項被佔用而保留" -f ($targets.Count - $locked), $locked)

if (Get-Command scoop) {
    scoop cache rm *
    scoop cleanup *
}

Write-Host ("C: 可用 {0} GB" -f (Get-FreeGB))
