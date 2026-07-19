[CmdletBinding()]
param(
    [string]$Distribution = 'Ubuntu'
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

# 将当前仓库路径转换为 WSL 路径，并复用 Ubuntu 确定性脚本。
$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..')).Path
$ubuntuScript = $null

if ($repoRoot -match '^\\\\wsl(?:\.localhost)?\\([^\\]+)\\(.+)$') {
    $Distribution = $Matches[1]
    $ubuntuScript = '/' + ($Matches[2] -replace '\\', '/') + '/platforms/ubuntu/install-or-update-all.sh'
}
elseif ($repoRoot -match '^[A-Za-z]:\\') {
    $translated = wsl.exe --distribution $Distribution -- wslpath -a $repoRoot
    if ($LASTEXITCODE -ne 0) {
        throw '无法把 Windows repository path 转换为 WSL path。'
    }
    $ubuntuScript = ($translated | Select-Object -First 1).Trim() + '/platforms/ubuntu/install-or-update-all.sh'
}
else {
    throw "不支持的 repository path：$repoRoot"
}

Write-Host "将在 WSL Ubuntu 中执行：$ubuntuScript"
wsl.exe --distribution $Distribution -- bash $ubuntuScript
if ($LASTEXITCODE -ne 0) {
    throw "Ubuntu setup 失败，exit code: $LASTEXITCODE"
}
