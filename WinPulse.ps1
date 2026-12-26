<#
.SYNOPSIS
    WinPulse - Fast Windows network, DNS, and system health diagnostics.
#>
[CmdletBinding()]
param(
    [string]$TestHost = "github.com"
)

Write-Host "=== WinPulse Diagnostics ($env:COMPUTERNAME) ===" -ForegroundColor Cyan

Get-NetIPConfiguration | Where-Object { $_.NetAdapter.Status -eq "Up" } | ForEach-Object {
    $ip = ($_.IPv4Address | Select-Object -ExpandProperty IPAddress) -join ", "
    $gw = ($_.IPv4DefaultGateway | Select-Object -ExpandProperty NextHop) -join ", "
    $dns = ($_.DNSServer | Where-Object { $_.AddressFamily -eq 2 } | Select-Object -ExpandProperty ServerAddresses) -join ", "
    [PSCustomObject]@{
        Adapter = $_.InterfaceAlias
        IPv4    = $ip
        Gateway = $gw
        DNS     = $dns
    }
} | Format-Table -AutoSize

try {
    $sw = [Diagnostics.Stopwatch]::StartNew()
    $null = Resolve-DnsName -Name $TestHost -Type A -ErrorAction Stop
    $sw.Stop()
    Write-Host "[OK] DNS resolve ($TestHost): $($sw.ElapsedMilliseconds) ms" -ForegroundColor Green
} catch {
    Write-Host "[FAIL] DNS resolve ($TestHost): $($_.Exception.Message)" -ForegroundColor Red
}

Get-Service -Name Dnscache, wuauserv, LanmanWorkstation -ErrorAction SilentlyContinue |
    Select-Object Name, Status, StartType | Format-Table -AutoSize
