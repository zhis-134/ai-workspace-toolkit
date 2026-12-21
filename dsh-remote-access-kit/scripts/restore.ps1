<#
    DSH 手机远程访问 — 恢复上一次配置备份
    会先把当前配置再备份一份，然后用最近（或指定的）备份替换 cordis.patch.yml
#>
[CmdletBinding()]
param(
    [string]$DshHome = $(if ($env:DSH_HOME) { $env:DSH_HOME } else { Join-Path $env:USERPROFILE '.dsh' }),
    [string]$Profile = 'desktop',
    [string]$BackupFile = ''
)

$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false) } catch { }

Write-Host ''
Write-Host '============================================================' -ForegroundColor DarkCyan
Write-Host '  DSH 手机远程访问 - 恢复配置备份' -ForegroundColor Cyan
Write-Host '============================================================' -ForegroundColor DarkCyan

$dshHomePath = [IO.Path]::GetFullPath($DshHome)
$profileDir = Join-Path $dshHomePath ("profiles\" + $Profile)
$patchPath = Join-Path $profileDir 'cordis.patch.yml'
$backupDir = Join-Path $dshHomePath 'backups\remote-access-kit'

if (-not (Test-Path -LiteralPath $patchPath)) { Write-Host "[失败] 找不到当前配置：$patchPath" -ForegroundColor Red; exit 1 }

if ($BackupFile -eq '') {
    if (-not (Test-Path -LiteralPath $backupDir)) { Write-Host "[失败] 没有找到备份目录：$backupDir" -ForegroundColor Red; exit 1 }
    $cands = @(Get-ChildItem -LiteralPath $backupDir -Filter 'cordis.patch.*.bak' -File -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending)
    if ($cands.Count -eq 0) { Write-Host "[失败] 备份目录里没有 .bak 文件：$backupDir" -ForegroundColor Red; exit 1 }
    $chosen = $cands[0].FullName
} else {
    if (-not (Test-Path -LiteralPath $BackupFile)) { Write-Host "[失败] 指定的备份文件不存在：$BackupFile" -ForegroundColor Red; exit 1 }
    $chosen = (Resolve-Path -LiteralPath $BackupFile).Path
}

Write-Host ("将使用备份：{0}" -f $chosen)
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$safety = Join-Path $backupDir ("cordis.patch.before-restore." + $stamp + ".bak")
if (-not (Test-Path -LiteralPath $backupDir)) { New-Item -ItemType Directory -Path $backupDir -Force | Out-Null }
Copy-Item -LiteralPath $patchPath -Destination $safety -Force
Copy-Item -LiteralPath $chosen -Destination $patchPath -Force
Write-Host ("已恢复配置：{0}" -f $patchPath) -ForegroundColor Green
Write-Host ("恢复前的当前配置也已备份：{0}" -f $safety) -ForegroundColor Green
Write-Host ''
Write-Host '请完全退出并重新打开 DSH Desktop。恢复后手机远程入口可能需要重新运行「一键配置.cmd」。' -ForegroundColor Yellow
exit 0
