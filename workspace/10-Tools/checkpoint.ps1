param([Parameter(Mandatory)][string]$Project, [string]$BackupDirectory)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$tool = Join-Path $root '04-Skills/project-memory/scripts/memory.py'
$directory = Join-Path $root '03-Project-Memory'
$manifest = Get-Content -LiteralPath (Join-Path $Project 'docs/handoff/MANIFEST.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$identity = [guid]::Parse($manifest.project).ToString()
python -X utf8 $tool audit $Project | Out-Null
if ($LASTEXITCODE) { throw 'Review handoff changes and save first' }
$day = [DateTime]::UtcNow.ToString('yyyyMMdd')
$archive = Get-ChildItem -LiteralPath $directory -Filter "$identity-$day*-standard.zip" | Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (!$archive -or $archive.LastWriteTimeUtc -lt (Get-Item (Join-Path $Project 'docs/handoff/MANIFEST.json')).LastWriteTimeUtc) {
    python -X utf8 $tool pack $Project --out $directory
    if ($LASTEXITCODE) { throw 'Pack failed' }
    $archive = Get-ChildItem -LiteralPath $directory -Filter "$identity-*-standard.zip" | Sort-Object LastWriteTime -Descending | Select-Object -First 1
}
python -X utf8 $tool audit $archive.FullName | Out-Null
if ($LASTEXITCODE) { throw 'Archive failed verification' }
Get-FileHash -LiteralPath $archive.FullName
if ($BackupDirectory) {
    $target = Join-Path (Resolve-Path -LiteralPath $BackupDirectory).Path $archive.Name
    [IO.File]::Copy($archive.FullName,$target,$false)
    if ((Get-FileHash $target).Hash -ne (Get-FileHash $archive.FullName).Hash) { throw 'Backup verification failed' }
    "Verified copy: $target"
}
