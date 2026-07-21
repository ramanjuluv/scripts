<#
.SYNOPSIS
    Reports Windows memory pressure and the processes using the most RAM.

.DESCRIPTION
    Read-only by default. It does not clear the standby cache or trim process
    working sets because Windows uses cached memory to improve performance.
    -ShutdownWsl is the only mutating action and is explicitly opt-in.

.EXAMPLE
    .\memory-report.ps1

.EXAMPLE
    .\memory-report.ps1 -Top 20

.EXAMPLE
    .\memory-report.ps1 -ShutdownWsl -WhatIf
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidateRange(5, 50)]
    [int]$Top = 12,
    [switch]$ShutdownWsl
)

$ErrorActionPreference = 'Stop'
$os = Get-CimInstance Win32_OperatingSystem
[double]$totalGB = $os.TotalVisibleMemorySize / 1MB
[double]$freeGB = $os.FreePhysicalMemory / 1MB
[double]$usedGB = $totalGB - $freeGB
[double]$usedPercent = if ($totalGB) { ($usedGB / $totalGB) * 100 } else { 0 }

Write-Host 'Physical memory' -ForegroundColor Cyan
[pscustomobject]@{
    TotalGB     = [math]::Round($totalGB, 2)
    UsedGB      = [math]::Round($usedGB, 2)
    AvailableGB = [math]::Round($freeGB, 2)
    UsedPercent = [math]::Round($usedPercent, 1)
} | Format-List

Write-Host "Top $Top processes by working set" -ForegroundColor Cyan
$processProperties = @(
    'ProcessName'
    'Id'
    @{Name = 'WorkingSetMB'; Expression = { [math]::Round($_.WorkingSet64 / 1MB, 1) }}
    @{Name = 'PrivateMB'; Expression = { [math]::Round($_.PrivateMemorySize64 / 1MB, 1) }}
    @{Name = 'CPUSeconds'; Expression = { if ($null -ne $_.CPU) { [math]::Round($_.CPU, 1) }}}
)
Get-Process |
    Sort-Object WorkingSet64 -Descending |
    Select-Object -First $Top -Property $processProperties |
    Format-Table -AutoSize

$largeHosts = Get-Process -ErrorAction SilentlyContinue |
    Where-Object ProcessName -Match '^(vmmem|vmmemWSL|Docker Desktop|com\.docker\.backend)$' |
    Sort-Object WorkingSet64 -Descending
if ($largeHosts) {
    Write-Host 'WSL/Docker host processes' -ForegroundColor Cyan
    $largeHosts |
        Select-Object ProcessName, Id,
            @{Name = 'WorkingSetMB'; Expression = { [math]::Round($_.WorkingSet64 / 1MB, 1) }} |
        Format-Table -AutoSize
}

if ($usedPercent -ge 90) {
    Write-Warning 'Memory use is above 90%. Close or restart a confirmed high-usage application; do not terminate unknown system processes.'
} elseif ($usedPercent -ge 75) {
    Write-Host 'Memory use is elevated. Check the top-process table for a growing application or VM.' -ForegroundColor Yellow
} else {
    Write-Host 'Memory pressure is not currently high.' -ForegroundColor Green
}

Write-Host 'Note: cached/standby RAM is reusable and is not a leak. Avoid memory-cleaner utilities that repeatedly purge it.' -ForegroundColor DarkGray

if ($ShutdownWsl) {
    if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) {
        Write-Warning 'wsl.exe was not found.'
    } elseif ($PSCmdlet.ShouldProcess('all WSL distributions', 'Shut down running distributions and release their VM memory')) {
        Write-Warning 'Stopping WSL terminates Linux processes, containers, and unsaved terminal work.'
        wsl.exe --shutdown
    }
}
