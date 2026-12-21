# DSH 专用：只读盘点存储。不清理、不移动、不修改任何文件。
$homeDir = if ($env:DSH_HOME) { $env:DSH_HOME } else { "$HOME\.dsh" }
$profileDir = if ($env:DSH_PROFILE_DIR) { $env:DSH_PROFILE_DIR } else { "$homeDir\profiles\desktop" }
$workspace = Split-Path $PSScriptRoot
$local = $env:LOCALAPPDATA

Write-Output "DSH_HOME      : $homeDir"
Write-Output "DSH_PROFILE_DIR: $profileDir"
Write-Output "DSH_WORKSPACE : $workspace"
Write-Output "旧 Codex 根   : E:\AI-Workspace（本脚本只读盘点 DSH，不写入该目录）"
Write-Output ''

Get-PSDrive C,E | Select-Object Name,Used,Free | Format-Table | Out-String

$roots = @(
    "$homeDir\sessions",
    "$homeDir\storages",
    "$homeDir\memories",
    "$homeDir\skills",
    "$homeDir\backups",
    "$homeDir\remote-web-ui-registry",
    "$profileDir\package.json",
    "$profileDir\cordis.patch.yml",
    "$HOME\.agents\skills",
    "$local\npm-cache",
    "$local\pip\cache",
    "$workspace\01-Projects",
    "$workspace\02-AI-Data",
    "$workspace\03-Project-Memory",
    "$workspace\04-Skills",
    "$workspace\05-Cache",
    "$workspace\06-Backups",
    "$workspace\07-AI-Videos",
    "$workspace\08-Experiments",
    "$workspace\09-Chat-Archives",
    "$workspace\10-Tools"
)
foreach ($path in $roots) {
    if (!(Test-Path -LiteralPath $path)) { "$path : absent/inaccessible"; continue }
    $issues = @()
    $stats = Get-ChildItem -LiteralPath $path -File -Force -Recurse -ErrorAction SilentlyContinue -ErrorVariable +issues | Measure-Object Length -Sum
    "$path : $($stats.Count) files, $([long]$stats.Sum) bytes, $($issues.Count) errors"
}
$pkg = Join-Path $profileDir 'package.json'
if (Test-Path -LiteralPath $pkg) {
    try {
        $manifest = Get-Content -LiteralPath $pkg -Raw -Encoding UTF8 | ConvertFrom-Json
        $bundles = @()
        if ($manifest.dsh -and $manifest.dsh.profile -and $manifest.dsh.profile.bundles) { $bundles = @($manifest.dsh.profile.bundles) }
        Write-Output ("DSH profile bundles: " + $bundles.Count)
    } catch { Write-Output "DSH profile bundles: could not parse package.json" }
}
if (Test-Path -LiteralPath "$homeDir\skills") {
    Write-Output ("DSH user skills: " + ((Get-ChildItem -LiteralPath "$homeDir\skills" -Directory -Force | Select-Object -ExpandProperty Name) -join ', '))
}
