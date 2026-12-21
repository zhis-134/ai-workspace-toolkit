<#
    DSH 手机远程访问 — 一键配置（Windows / DSH Desktop）
    适用：已安装并启用 @linxin666/dsh-remote-web-ui 的 DSH Desktop profile（默认 desktop）
    作用：读取本机固定中继域名 → 备份并更新 profile 的 cordis.patch.yml → 输出固定网址
    不会安装/卸载任何插件，不会改动工作区文件，不需要管理员权限。
#>
[CmdletBinding()]
param(
    [string]$DshHome = $(if ($env:DSH_HOME) { $env:DSH_HOME } else { Join-Path $env:USERPROFILE '.dsh' }),
    [string]$Profile = 'desktop',
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false) } catch { }

function Write-Title([string]$text) {
    Write-Host ''
    Write-Host '============================================================' -ForegroundColor DarkCyan
    Write-Host "  $text" -ForegroundColor Cyan
    Write-Host '============================================================' -ForegroundColor DarkCyan
}
function Stop-WithError([string]$message, [string]$hint = '') {
    Write-Host ''
    Write-Host "[未完成] $message" -ForegroundColor Red
    if ($hint -ne '') { Write-Host "         $hint" -ForegroundColor Yellow }
    exit 1
}
function Get-LineArray($lines) {
    if ($null -eq $lines) { return @() }
    return @($lines)
}
function Get-TopLevelBlocks([string[]]$allLines) {
    $starts = New-Object System.Collections.Generic.List[int]
    for ($i = 0; $i -lt $allLines.Count; $i++) {
        if ($allLines[$i] -match '^-(?:[ \t]|$)') { [void]$starts.Add($i) }
    }
    return ,$starts
}
function Get-BlockId([string]$firstLine) {
    $m = [regex]::Match($firstLine, '^-\s+id:\s*[''"]?([^''"\s]+)')
    if ($m.Success) { return $m.Groups[1].Value }
    return ''
}

function Merge-ConnectionBlock([string[]]$blockLines, [string]$hostName) {
    $list = New-Object System.Collections.ArrayList
    foreach ($ln in (Get-LineArray $blockLines)) { [void]$list.Add([string]$ln) }

    foreach ($ln in $list) {
        if ($ln -match ('^\s*-\s*[''"]?' + [regex]::Escape($hostName) + '[''"]?\s*$')) { return ,($list.ToArray()) }
    }

    $ti = -1
    for ($i = 0; $i -lt $list.Count; $i++) {
        $m = [regex]::Match($list[$i], '^([ \t]*)trustedHosts[ \t]*:[ \t]*(.*)$')
        if ($m.Success) {
            $ti = $i
            $indent = $m.Groups[1].Value
            $val = $m.Groups[2].Value.Trim()
            if ($val -match '^\[\s*\]$' -or $val -eq '' -or $val -eq '~' -or $val -eq 'null') {
                if ($val -match '^\[\s*\]$') { $list[$i] = $indent + 'trustedHosts:' }
                $list.Insert($i + 1, $indent + '  - ' + $hostName)
                return ,($list.ToArray())
            }
            if ($val.StartsWith('[')) {
                $inner = $val.Trim()
                if ($inner.EndsWith(']')) {
                    $inside = $inner.Substring(1, $inner.Length - 2).Trim()
                    if ($inside -eq '') { $list[$i] = $indent + 'trustedHosts:' }
                    else { $list[$i] = $indent + 'trustedHosts: [' + $inside + ', ' + $hostName + ']' }
                    return ,($list.ToArray())
                }
            }
            if ($val -eq '') { $list.Insert($i + 1, $indent + '  - ' + $hostName); return ,($list.ToArray()) }
            throw 'connection.trustedHosts 使用了脚本不认识的写法，请按使用说明手动把本机固定域名加入 trustedHosts。'
        }
    }

    $ci = -1
    for ($i = 0; $i -lt $list.Count; $i++) {
        $m = [regex]::Match($list[$i], '^([ \t]*)config[ \t]*:[ \t]*(.*)$')
        if ($m.Success) {
            $ci = $i
            $cindent = $m.Groups[1].Value
            $cval = $m.Groups[2].Value.Trim()
            if ($cval -eq '' -or $cval -eq '{}') {
                if ($cval -eq '{}') { $list[$i] = $cindent + 'config:' }
                $list.Insert($i + 1, $cindent + '  trustedHosts:')
                $list.Insert($i + 2, $cindent + '    - ' + $hostName)
                return ,($list.ToArray())
            }
            throw 'connection.config 使用了脚本不认识的写法，请按使用说明手动把本机固定域名加入 trustedHosts。'
        }
    }

    # 没有 config：在块末尾追加
    [void]$list.Add('  config:')
    [void]$list.Add('    trustedHosts:')
    [void]$list.Add('      - ' + $hostName)
    return ,($list.ToArray())
}

Write-Title 'DSH 手机远程访问 - 一键配置'

$dshHomePath = [IO.Path]::GetFullPath($DshHome)
$profileDir = Join-Path $dshHomePath ("profiles\" + $Profile)
$patchPath = Join-Path $profileDir 'cordis.patch.yml'
$packagePath = Join-Path $profileDir 'package.json'
$bridgePath = Join-Path $dshHomePath 'remote-web-ui-relay-bridge.json'
$registryPath = Join-Path $dshHomePath ("remote-web-ui-registry\" + $Profile + '.json')
$nodePkgPath = Join-Path $profileDir 'node_modules\@linxin666\dsh-remote-web-ui\package.json'

Write-Host ("DSH 数据目录 : {0}" -f $dshHomePath)
Write-Host ("Profile      : {0}" -f $Profile)

if (-not (Test-Path -LiteralPath $patchPath)) {
    Stop-WithError "找不到 profile 配置文件：$patchPath" '请确认这台电脑装了 DSH Desktop，并至少启动过一次 DSH。若你的 DSH 数据目录不是 %USERPROFILE%\.dsh，请手动编辑使用说明中的配置。'
}
if (-not (Test-Path -LiteralPath $packagePath)) {
    Stop-WithError "找不到 profile 清单：$packagePath" '请确认 Profile 名称；DSH Desktop 默认是 desktop。'
}

# 1) 确认插件已经安装并启用
try { $pkg = Get-Content -LiteralPath $packagePath -Raw -Encoding UTF8 | ConvertFrom-Json }
catch { Stop-WithError '读取 profile package.json 失败。' $_.Exception.Message }

$hasDep = $false
if ($pkg.dependencies) {
    foreach ($prop in $pkg.dependencies.PSObject.Properties) {
        if ($prop.Name -eq '@linxin666/dsh-remote-web-ui') { $hasDep = $true }
    }
}
$hasBundle = $false
if ($pkg.dsh -and $pkg.dsh.profile -and $pkg.dsh.profile.bundles) {
    foreach ($b in @($pkg.dsh.profile.bundles)) { if ($b -eq '@linxin666/dsh-remote-web-ui') { $hasBundle = $true } }
}
if (-not $hasDep -or -not $hasBundle) {
    Stop-WithError '这个 profile 里没有已启用的 @linxin666/dsh-remote-web-ui 插件。' '请先在 DSH 的「插件 → 已安装 → 远程访问」安装并打开它，再重新运行本脚本。'
}
$pluginVersion = '(版本未知)'
if (Test-Path -LiteralPath $nodePkgPath) {
    try { $pluginVersion = (Get-Content -LiteralPath $nodePkgPath -Raw -Encoding UTF8 | ConvertFrom-Json).version } catch { }
}
Write-Host ("远程访问插件 : @linxin666/dsh-remote-web-ui {0}  [已安装并启用]" -f $pluginVersion) -ForegroundColor Green

# 2) 读取本机固定中继域名（每个 profile 自己生成，不能照抄别人的）
$hostName = $null
$bridgeState = $null
if (Test-Path -LiteralPath $bridgePath) {
    try {
        $bridge = Get-Content -LiteralPath $bridgePath -Raw -Encoding UTF8 | ConvertFrom-Json
        $bridgeState = [string]$bridge.state
        if ($bridge.hostname) { $hostName = ([string]$bridge.hostname).Trim().ToLowerInvariant() }
    } catch { }
}
if (-not $hostName -and (Test-Path -LiteralPath $registryPath)) {
    try {
        $reg = Get-Content -LiteralPath $registryPath -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($reg.id) { $hostName = ([string]$reg.id).Trim().ToLowerInvariant() + '.dsh-market.com' }
    } catch { }
}
if (-not $hostName) {
    Stop-WithError '还拿不到这台电脑的固定中继域名。' '请先在 DSH 中打开 插件 → 已安装 → 远程访问，确认它「运行中」且「固定域名中继」开启；等 5~10 秒后重新运行本脚本。'
}
if ($hostName -notmatch '^[a-z0-9][a-z0-9.-]*\.dsh-market\.com$') {
    Stop-WithError "固定中继域名格式不正确：$hostName" '请确认 remote-web-ui-relay-bridge.json 的 hostname 字段。'
}
$publicBase = "https://$hostName"
Write-Host ("本机固定域名 : {0}" -f $publicBase) -ForegroundColor Green
if ($bridgeState -ne 'connected') {
    Write-Host ("[提醒] 中继当前状态是 '{0}'。配置仍会写入，但请确认 DSH 已经启动并联网。" -f $bridgeState) -ForegroundColor Yellow
}

# 3) 读取并分析 patch
$origText = [IO.File]::ReadAllText($patchPath, [Text.Encoding]::UTF8)
$nl = "`n"
if ($origText.Contains("`r`n")) { $nl = "`r`n" }
$endsWithNewline = $origText.EndsWith("`n")
$split = [regex]::Split($origText, "`r?`n")
$lines = New-Object System.Collections.ArrayList
for ($i = 0; $i -lt $split.Length; $i++) {
    if ($i -eq $split.Length - 1 -and $split[$i] -eq '' -and $endsWithNewline) { continue }
    [void]$lines.Add([string]$split[$i])
}
if ($lines.Count -eq 0) { [void]$lines.Add('') }

$starts = Get-TopLevelBlocks ($lines.ToArray())
$prefixCount = if ($starts.Count -gt 0) { $starts[0] } else { $lines.Count }
$prefix = @()
if ($prefixCount -gt 0) { $prefix = @($lines.GetRange(0, $prefixCount).ToArray()) }

$blocks = New-Object System.Collections.ArrayList
for ($bi = 0; $bi -lt $starts.Count; $bi++) {
    $s = $starts[$bi]
    $e = if ($bi + 1 -lt $starts.Count) { $starts[$bi + 1] } else { $lines.Count }
    $bl = @($lines.GetRange($s, ($e - $s)).ToArray())
    $id = Get-BlockId ($bl[0])
    [void]$blocks.Add([pscustomobject]@{ Id = $id; Lines = $bl })
}

$remoteLines = @(
    '- id: remote-web-ui',
    '  disabled: false',
    '  config:',
    '    autoTunnel: false',
    '    relay: true',
    ("    publicBaseUrl: " + $publicBase),
    '    idleExpireMs: 31536000000'
)
$newConnectionLines = @(
    '- id: connection',
    '  name: "@deepseek-ai/dsh-client-connection"',
    '  config:',
    '    trustedHosts:',
    ("      - " + $hostName)
)

$remoteFound = $false
$connFound = $false
for ($i = 0; $i -lt $blocks.Count; $i++) {
    if ($blocks[$i].Id -eq 'remote-web-ui') {
        $blocks[$i].Lines = $remoteLines
        $remoteFound = $true
    }
    elseif ($blocks[$i].Id -eq 'connection') {
        $blocks[$i].Lines = Merge-ConnectionBlock ($blocks[$i].Lines) $hostName
        $connFound = $true
    }
}
if (-not $remoteFound) { [void]$blocks.Add([pscustomobject]@{ Id = 'remote-web-ui'; Lines = $remoteLines }) }
if (-not $connFound) { [void]$blocks.Add([pscustomobject]@{ Id = 'connection'; Lines = $newConnectionLines }) }

$outLines = New-Object System.Collections.ArrayList
foreach ($ln in $prefix) { [void]$outLines.Add($ln) }
foreach ($b in $blocks) { foreach ($ln in $b.Lines) { [void]$outLines.Add($ln) } }
# 去掉重建时可能出现的连续重复空行（不影响 YAML）；最多保留一个空行
$clean = New-Object System.Collections.ArrayList
$prevBlank = $false
foreach ($ln in $outLines) {
    $isBlank = ($ln.Trim() -eq '')
    if ($isBlank -and $prevBlank) { continue }
    [void]$clean.Add($ln)
    $prevBlank = $isBlank
}
$newText = ($clean.ToArray() -join $nl) + $nl

Write-Host ''
Write-Host '即将写入的配置要点：' -ForegroundColor Cyan
Write-Host ('  remote-web-ui : autoTunnel=false, relay=true, publicBaseUrl=' + $publicBase + ', idleExpireMs=31536000000')
Write-Host ('  connection    : trustedHosts += ' + $hostName)
Write-Host ''

if ($DryRun) {
    Write-Host '--- DryRun：仅预览，不写文件 ---' -ForegroundColor Yellow
    Write-Host $newText
    exit 0
}

# 4) 备份
$backupDir = Join-Path $dshHomePath 'backups\remote-access-kit'
if (-not (Test-Path -LiteralPath $backupDir)) { New-Item -ItemType Directory -Path $backupDir -Force | Out-Null }
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$backupPath = Join-Path $backupDir ("cordis.patch." + $stamp + ".bak")
Copy-Item -LiteralPath $patchPath -Destination $backupPath -Force
Write-Host ("已备份原配置 : {0}" -f $backupPath) -ForegroundColor Green

# 5) 写入
if ($newText -eq $origText) {
    Write-Host '配置已经是目标状态，无需修改。' -ForegroundColor Green
} else {
    [IO.File]::WriteAllText($patchPath, $newText, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host ("已写入配置   : {0}" -f $patchPath) -ForegroundColor Green
}

# 6) 输出结果 & 下一步
$resultFile = Join-Path (Split-Path -Parent $PSScriptRoot) '配置结果.txt'
$resultText = @(
    'DSH 手机远程访问 — 本机固定入口',
    '',
    ('固定网址（配对后保存到手机书签）: ' + $publicBase + '/'),
    ('固定域名: ' + $hostName),
    ('配置文件: ' + $patchPath),
    ('配置备份: ' + $backupPath),
    '',
    '下一步:',
    '1. 完全退出 DSH Desktop，再重新打开（如果它已经开着）。',
    '2. 电脑上 插件 -> 已安装 -> 远程访问（或在设置里），等它显示运行中；也可运行 验证配置.cmd。',
    '3. 点左下角手机图标，用手机扫当前二维码（一次即可，不需要同 Wi-Fi）。',
    '4. 进入 DSH 后，把上面的「固定网址」添加到手机浏览器书签/主屏幕；以后直接打开它即可。'
) -join "`r`n"
try { [IO.File]::WriteAllText($resultFile, $resultText, (New-Object System.Text.UTF8Encoding($true))) } catch { }

Write-Host ''
Write-Title '配置写入完成！'
Write-Host ('  手机固定网址 : ' + $publicBase + '/') -ForegroundColor Green
Write-Host '  以后手机书签只存这个根网址（后面不要带 pair-accept?...）。' -ForegroundColor Green
Write-Host ''
Write-Host '下一步：' -ForegroundColor Cyan
Write-Host '  1) 完全退出并重新打开 DSH Desktop（让新配置生效）。'
Write-Host '  2) 双击「验证配置.cmd」，确认公网接口返回 200（不是 403 forbidden）。'
Write-Host '  3) 点 DSH 左下角手机图标，用手机流量扫当前二维码，完成首次配对。'
Write-Host '  4) 进入手机 DSH 后，把这个根网址加到手机浏览器书签/主屏幕。'
Write-Host ''
Write-Host ('结果也保存在：' + $resultFile)
Write-Host ''
exit 0
