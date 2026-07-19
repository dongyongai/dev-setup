[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

# Windows 宿主层负责 Windows Terminal 与 WSL；语言和 Docker Engine 安装在 Ubuntu 内。
if ($env:OS -ne 'Windows_NT') {
    throw '此脚本仅支持 Windows。'
}

if (-not (Get-Command winget.exe -ErrorAction SilentlyContinue)) {
    throw '未找到 WinGet。请先从 Microsoft Store 安装或更新 App Installer。'
}

function Install-Or-UpgradeWingetPackage {
    param([Parameter(Mandatory)][string]$Id)

    $installed = winget.exe list --id $Id --exact --accept-source-agreements 2>$null
    if ($LASTEXITCODE -eq 0 -and $installed -match [regex]::Escape($Id)) {
        Write-Host "正在更新 $Id ..."
        winget.exe upgrade --id $Id --exact --silent --accept-source-agreements --accept-package-agreements
        if ($LASTEXITCODE -ne 0) {
            Write-Host "$Id 可能已经是最新版本，继续执行。"
        }
    }
    else {
        Write-Host "正在安装 $Id ..."
        winget.exe install --id $Id --exact --silent --accept-source-agreements --accept-package-agreements
        if ($LASTEXITCODE -ne 0) {
            throw "$Id 安装失败，WinGet exit code: $LASTEXITCODE"
        }
    }
}

Install-Or-UpgradeWingetPackage -Id 'Microsoft.WindowsTerminal'

$wslAnswer = Read-Host '是否安装或更新 WSL 与 Ubuntu？[y/N]'
if ($wslAnswer -match '^(?i:y|yes)$') {
    wsl.exe --update
    $distros = @(wsl.exe --list --quiet 2>$null | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    $ubuntuDistro = $distros | Where-Object { $_ -match '^Ubuntu(?:-|$)' } | Select-Object -First 1
    if (-not $ubuntuDistro) {
        Write-Host '正在安装 WSL Ubuntu。该步骤可能要求管理员权限或重启 Windows。'
        wsl.exe --install --distribution Ubuntu
        Write-Host '如果系统提示重启，请重启后打开 Ubuntu，完成 Linux 用户创建，再重新运行此脚本。'
    }
    else {
        Write-Host "已检测到 Ubuntu WSL distribution：$ubuntuDistro"
    }
}
else {
    Write-Host '已跳过 WSL 与 Ubuntu 安装。'
}

$ubuntuAnswer = Read-Host '是否在已安装的 WSL Ubuntu 中运行 Ubuntu 环境脚本？[y/N]'
if ($ubuntuAnswer -match '^(?i:y|yes)$') {
    $availableUbuntu = @(wsl.exe --list --quiet 2>$null | ForEach-Object { $_.Trim() } | Where-Object { $_ -match '^Ubuntu(?:-|$)' }) | Select-Object -First 1
    if (-not $availableUbuntu) {
        throw '尚未找到可运行的 Ubuntu WSL distribution。请先完成安装、重启和 Linux 用户创建。'
    }
    & "$PSScriptRoot\scripts\invoke-ubuntu-setup.ps1" -Distribution $availableUbuntu
}
else {
    Write-Host '已跳过 WSL Ubuntu 内部环境配置。'
}

Write-Host ''
Write-Host 'Windows 宿主环境处理完成。'
Write-Host '手动步骤：'
Write-Host '1. 在 Windows 安装 Maple Mono NF。'
Write-Host '2. 打开 Windows Terminal > Settings > Ubuntu > Appearance，将 Font face 设置为 Maple Mono NF。'
Write-Host '3. 建议把项目保存在 WSL 的 ~/workspace，而不是 /mnt/c 下。'
Write-Host 'Terminal Emulator 推荐：Windows Terminal（本脚本已负责安装或更新）。'
