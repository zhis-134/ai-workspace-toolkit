$homeDir = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { "$HOME\.codex" }
$local = $env:LOCALAPPDATA
$roots = @($homeDir,"$homeDir\sessions","$homeDir\archived_sessions","$homeDir\skills","$HOME\.agents\skills","$homeDir\config.toml","$homeDir\logs_2.sqlite","$homeDir\log","$homeDir\mcp","$local\npm-cache","$local\pip\cache",$env:TEMP,"$env:APPDATA\Codex","$local\Packages\OpenAI.Codex_2p2nqsd0c76g0",(Split-Path $PSScriptRoot))
Get-PSDrive C,E | Select-Object Name,Used,Free | Format-Table | Out-String
foreach ($path in $roots) {
    if (!(Test-Path -LiteralPath $path)) { "$path : absent/inaccessible"; continue }
    $issues = @()
    $stats = Get-ChildItem -LiteralPath $path -File -Force -Recurse -ErrorAction SilentlyContinue -ErrorVariable +issues | Measure-Object Length -Sum
    "$path : $($stats.Count) files, $([long]$stats.Sum) bytes, $($issues.Count) errors"
}
if (Test-Path "$homeDir\config.toml") {
    "MCP table count: " + @(Select-String -Path "$homeDir\config.toml" -Pattern '^\s*\[mcp_servers\.[^.\]]+\]').Count
}
