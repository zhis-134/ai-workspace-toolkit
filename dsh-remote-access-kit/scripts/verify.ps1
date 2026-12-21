<#
    DSH 手机远程访问 — 配置验证（只读，不修改任何文件）
#>
[CmdletBinding()]
param(
    [string]$DshHome = $(if ($env:DSH_HOME) { $env:DSH_HOME } else { Join-Path $env:USERPROFILE '.dsh' }),
    [string]$Profile = 'desktop'
)

$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false) } catch { }
try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }

Write-Host ''
Write-Host '============================================================' -ForegroundColor DarkCyan
Write-Host '  DSH 手机远程访问 - 配置验证（只读检查）' -ForegroundColor Cyan
Write-Host '============================================================' -ForegroundColor DarkCyan

$problems = 0
function Report-OK([string]$msg) { Write-Host ("[OK]   " + $msg) -ForegroundColor Green }
function Report-Bad([string]$msg) { Write-Host ("[失败] " + $msg) -ForegroundColor Red; $script:problems++ }
function Report-Warn([string]$msg) { Write-Host ("[提醒] " + $msg) -ForegroundColor Yellow }

$dshHomePath = [IO.Path]::GetFullPath($DshHome)
$profileDir = Join-Path $dshHomePath ("profiles\" + $Profile)
$patchPath = Join-Path $profileDir 'cordis.patch.yml'
$bridgePath = Join-Path $dshHomePath 'remote-web-ui-relay-bridge.json'
$registryPath = Join-Path $dshHomePath ("remote-web-ui-registry\" + $Profile + '.json')

if (Test-Path -LiteralPath $patchPath) { Report-OK "找到 profile 配置：$patchPath" }
else { Report-Bad "找不到 profile 配置：$patchPath"; exit 1 }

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
    try { $reg = Get-Content -LiteralPath $registryPath -Raw -Encoding UTF8 | ConvertFrom-Json; $hostName = ([string]$reg.id).Trim().ToLowerInvariant() + '.dsh-market.com' } catch { }
}
if (-not $hostName) { Report-Bad '拿不到固定中继域名（remote-web-ui-relay-bridge.json 不存在或没有 hostname）。请先启动 DSH 并确认远程访问插件运行中。'; exit 1 }
Report-OK "本机固定域名：$hostName"

if ($bridgeState -eq 'connected') { Report-OK '固定中继桥接状态：connected' }
else { Report-Warn "固定中继桥接状态现在不是 connected（是 '$bridgeState'）。如果 DSH 没开，请先打开它；再运行本验证。" }

$text = [IO.File]::ReadAllText($patchPath, [Text.Encoding]::UTF8)

if ($text -match '(?m)^-\s+id:\s*remote-web-ui\s*$') { Report-OK 'cordis.patch.yml 中有 remote-web-ui 配置行' }
else { Report-Bad 'cordis.patch.yml 中没有 remote-web-ui 配置行。请先运行「一键配置.cmd」。' }

if ($text -match ('(?m)^\s*publicBaseUrl:\s*https://' + [regex]::Escape($hostName) + '\s*$')) { Report-OK "publicBaseUrl 指向本机固定域名 https://$hostName" }
else { Report-Bad 'publicBaseUrl 与本机固定域名不一致（或缺失）。请重新运行「一键配置.cmd」。' }

if ($text -match '(?m)^\s*autoTunnel:\s*false\s*$') { Report-OK 'autoTunnel 已关闭（使用固定中继，不依赖 Cloudflare 临时隧道）' }
else { Report-Warn '没有看到 autoTunnel: false；请重新运行「一键配置.cmd」，否则插件可能仍尝试自动公网隧道。' }

if ($text -match '(?m)^\s*idleExpireMs:\s*31536000000\s*$') { Report-OK 'idleExpireMs = 31536000000（空闲过期 365 天）' }
else { Report-Warn '没有看到 idleExpireMs: 31536000000；空闲过期可能仍是默认 30 天。重新运行「一键配置.cmd」即可。' }

$connOk = $false
if ($text -match '(?ms)^-\s+id:\s*connection\s*\r?\n(.*?)(?=^-\s|\z)') {
    $connBlock = $Matches[0]
    if ($connBlock -match ('(?m)^\s*-\s*[''"]?' + [regex]::Escape($hostName) + '[''"]?\s*$')) { $connOk = $true }
}
if ($connOk) { Report-OK "connection.trustedHosts 已包含 $hostName" }
else { Report-Bad "connection.trustedHosts 没有包含 $hostName（手机联网时会出现 403 forbidden）。请重新运行「一键配置.cmd」并重启 DSH。" }

Write-Host ''
Write-Host '正在请求公网状态接口（相当于手机第一次打开时访问的入口）...' -ForegroundColor Cyan
$publicOk = $false
try {
    $resp = Invoke-WebRequest -Uri ("https://$hostName/api/pair/status") -UseBasicParsing -TimeoutSec 25
    $statusCode = [int]$resp.StatusCode
    $body = [string]$resp.Content
    if ($statusCode -eq 200 -and $body -match '"ok"\s*:\s*true') {
        $publicOk = $true
        Report-OK "公网返回 HTTP 200：$($body.Trim())"
    } else {
        Report-Bad ("公网返回异常：HTTP " + $statusCode + " " + $body)
    }
} catch {
    $errText = $_.Exception.Message
    try { if ($_.Exception.Response -and $_.Exception.Response.StatusCode) { $errText = 'HTTP ' + [int]$_.Exception.Response.StatusCode + ' ' + $errText } } catch { }
    Report-Bad ("访问公网地址失败：" + $errText)
    Report-Warn '常见原因：DSH 还没重启/没启动、没联网、或这次配置的 trustedHosts 未生效（403 forbidden 会在这里出现）。'
}

Write-Host ''
if ($problems -eq 0 -and $publicOk) {
    Write-Host '============================================================' -ForegroundColor Green
    Write-Host '  验证通过！公网入口正常。现在去 DSH 点「手机图标」扫码即可。' -ForegroundColor Green
    Write-Host ("  手机配对后的书签地址： https://" + $hostName + "/") -ForegroundColor Green
    Write-Host '============================================================' -ForegroundColor Green
    exit 0
} else {
    Write-Host '============================================================' -ForegroundColor Yellow
    Write-Host ("  有 " + $problems + " 项需要处理。请按上面的提示操作；修改配置后请完全重启 DSH 再验证。") -ForegroundColor Yellow
    Write-Host '============================================================' -ForegroundColor Yellow
    exit 1
}
