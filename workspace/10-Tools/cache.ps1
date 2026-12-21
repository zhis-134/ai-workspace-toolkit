$workspace = Split-Path $PSScriptRoot
$env:npm_config_cache = Join-Path $workspace '05-Cache\npm'
$env:PIP_CACHE_DIR = Join-Path $workspace '05-Cache\pip'
