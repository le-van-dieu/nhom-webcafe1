$ErrorActionPreference = 'Stop'
$folder = Join-Path $env:LOCALAPPDATA 'MocCafe'
$pidFile = Join-Path $folder 'cafe-tunnel.pid'
if (!(Test-Path -LiteralPath $pidFile)) { Write-Host 'Webhook Cafe khong chay nen.'; return }
$relayId = [int](Get-Content -LiteralPath $pidFile -First 1)
$scriptPath = Join-Path $PSScriptRoot 'cafe-sepay.cjs'
$relay = Get-CimInstance Win32_Process -Filter "ProcessId=$relayId AND Name='node.exe'"
if (!$relay -or !$relay.CommandLine.Contains($scriptPath)) {
    Write-Host 'Khong tim thay tien trinh webhook Cafe.'
    return
}
$tunnels = Get-CimInstance Win32_Process -Filter "ParentProcessId=$relayId AND Name='cloudflared.exe'"
foreach ($tunnel in $tunnels) {
    if ($tunnel.CommandLine.Contains((Join-Path $folder 'cafe-empty.yml'))) {
        Stop-Process -Id $tunnel.ProcessId
    }
}
Wait-Process -Id $relayId -Timeout 3 -ErrorAction SilentlyContinue
$relay = Get-CimInstance Win32_Process -Filter "ProcessId=$relayId AND Name='node.exe'"
if ($relay -and $relay.CommandLine.Contains($scriptPath)) { Stop-Process -Id $relayId }
Write-Host 'Da dung webhook tam cua Cafe.'
