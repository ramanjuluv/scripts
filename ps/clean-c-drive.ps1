<#
.SYNOPSIS
    Safely previews or removes old Windows cache files.

.DESCRIPTION
    The default mode is read-only: it inventories cache files older than the
    requested age and estimates reclaimable disk space. Nothing is deleted
    unless -Apply is supplied.

    This script deliberately does not delete application settings, WSL data,
    Docker volumes, package installations, browser profiles, or editor data.
    Broader cache operations require explicit switches.

.EXAMPLE
    .\clean-c-drive.ps1
    Preview user-cache files older than seven days.

.EXAMPLE
    .\clean-c-drive.ps1 -MinimumAgeDays 14 -Apply
    Remove only the reported user-cache files.

.EXAMPLE
    .\clean-c-drive.ps1 -Apply -IncludeDeveloperCaches -WhatIf
    Preview the exact optional developer-cache commands.

.EXAMPLE
    .\clean-c-drive.ps1 -All
    Preview every supported non-personal-data cleanup category.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidateRange(1, 365)]
    [int]$MinimumAgeDays = 7,

    [switch]$Apply,
    [switch]$All,
    [switch]$IncludeSystemCaches,
    [switch]$IncludeDeveloperCaches,
    [switch]$IncludeDockerBuildCache,
    [switch]$IncludeWindowsComponentCleanup,
    [switch]$IncludeRecycleBin
)

$ErrorActionPreference = 'Continue'
$cutoff = (Get-Date).AddDays(-$MinimumAgeDays)
$removedBytes = [long]0
$failedFiles = 0

if ($All) {
    $IncludeSystemCaches = $true
    $IncludeDeveloperCaches = $true
    $IncludeDockerBuildCache = $true
    $IncludeWindowsComponentCleanup = $true
}

function Format-ByteSize {
    param([long]$Bytes)
    if ($Bytes -ge 1TB) { return '{0:N2} TB' -f ($Bytes / 1TB) }
    if ($Bytes -ge 1GB) { return '{0:N2} GB' -f ($Bytes / 1GB) }
    if ($Bytes -ge 1MB) { return '{0:N2} MB' -f ($Bytes / 1MB) }
    if ($Bytes -ge 1KB) { return '{0:N2} KB' -f ($Bytes / 1KB) }
    return "$Bytes bytes"
}

function Test-IsAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]::new($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Get-OldCacheFiles {
    param([Parameter(Mandatory)] [string]$Path)

    if (-not (Test-Path -LiteralPath $Path -PathType Container)) { return }
    Get-ChildItem -LiteralPath $Path -File -Force -Recurse -ErrorAction SilentlyContinue |
        Where-Object {
            $_.LastWriteTime -lt $cutoff -and
            -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint)
        }
}

function Measure-CacheTarget {
    param([Parameter(Mandatory)] [pscustomobject]$Target)

    [long]$bytes = 0
    [long]$count = 0
    foreach ($file in (Get-OldCacheFiles -Path $Target.Path)) {
        $count++
        $bytes += $file.Length
    }
    [pscustomobject]@{
        Name  = $Target.Name
        Path  = $Target.Path
        Files = $count
        Bytes = $bytes
        Size  = Format-ByteSize $bytes
    }
}

function Remove-CacheTarget {
    param(
        [Parameter(Mandatory)] [pscustomobject]$Target,
        [Parameter(Mandatory)] [pscustomobject]$Measurement
    )

    if ($Measurement.Files -eq 0) { return }
    $description = "Delete $($Measurement.Files) cache files ($($Measurement.Size)) older than $MinimumAgeDays days"
    if (-not $PSCmdlet.ShouldProcess($Target.Path, $description)) { return }

    foreach ($file in (Get-OldCacheFiles -Path $Target.Path)) {
        try {
            $length = $file.Length
            Remove-Item -LiteralPath $file.FullName -Force -ErrorAction Stop
            $script:removedBytes += $length
        } catch {
            $script:failedFiles++
            Write-Verbose "Skipped $($file.FullName): $($_.Exception.Message)"
        }
    }

    # Remove only directories that became empty. Remove-Item without -Recurse
    # refuses non-empty directories, preventing accidental tree deletion.
    Get-ChildItem -LiteralPath $Target.Path -Directory -Force -Recurse -ErrorAction SilentlyContinue |
        Where-Object {
            $_.LastWriteTime -lt $cutoff -and
            -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint)
        } |
        Sort-Object FullName -Descending |
        Remove-Item -Force -ErrorAction SilentlyContinue
}

function Invoke-OptionalCommand {
    param(
        [Parameter(Mandatory)] [string]$Name,
        [Parameter(Mandatory)] [string]$Command,
        [Parameter(Mandatory)] [string[]]$Arguments
    )

    if (-not (Get-Command $Command -ErrorAction SilentlyContinue)) {
        Write-Verbose "$Name skipped because $Command is not installed."
        return
    }
    if ($PSCmdlet.ShouldProcess($Name, "$Command $($Arguments -join ' ')")) {
        & $Command @Arguments
        if ($LASTEXITCODE -ne 0) {
            Write-Warning "$Name returned exit code $LASTEXITCODE."
        }
    }
}

$targets = [Collections.Generic.List[object]]::new()
$candidateTargets = @(
    [pscustomobject]@{ Name = 'User temporary files'; Path = $env:TEMP },
    [pscustomobject]@{ Name = 'Application crash dumps'; Path = (Join-Path $env:LOCALAPPDATA 'CrashDumps') },
    [pscustomobject]@{ Name = 'DirectX shader cache'; Path = (Join-Path $env:LOCALAPPDATA 'D3DSCache') },
    [pscustomobject]@{ Name = 'Windows error reports'; Path = (Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\WER') }
)

$seenPaths = @{}
foreach ($target in $candidateTargets) {
    if ($target.Path -and -not $seenPaths.ContainsKey($target.Path)) {
        $seenPaths[$target.Path] = $true
        $targets.Add($target)
    }
}

$isAdministrator = Test-IsAdministrator
if ($IncludeSystemCaches) {
    if (-not $isAdministrator) {
        Write-Warning 'System caches require an elevated PowerShell session; user caches will still be processed.'
    } else {
        $targets.Add([pscustomobject]@{ Name = 'Windows temporary files'; Path = (Join-Path $env:SystemRoot 'Temp') })
        $targets.Add([pscustomobject]@{ Name = 'System error reports'; Path = (Join-Path $env:ProgramData 'Microsoft\Windows\WER') })
    }
}

Write-Host "Scanning cache files older than $MinimumAgeDays days (before $cutoff)..." -ForegroundColor Cyan
$measurements = foreach ($target in $targets) { Measure-CacheTarget -Target $target }
$measurements | Format-Table Name, Files, Size, Path -AutoSize
[long]$estimatedBytes = ($measurements | Measure-Object Bytes -Sum).Sum
Write-Host "Estimated safe cache cleanup: $(Format-ByteSize $estimatedBytes)" -ForegroundColor Green

if (-not $Apply) {
    $optionalPreview = @()
    if ($IncludeDeveloperCaches) {
        $optionalPreview += 'Developer download caches: NuGet HTTP/temp, npm, pnpm prune, pip'
    }
    if ($IncludeDockerBuildCache) {
        $optionalPreview += "Docker: unused build cache and dangling images older than $MinimumAgeDays days"
    }
    if ($IncludeWindowsComponentCleanup) {
        $optionalPreview += 'Windows: standard DISM StartComponentCleanup (Administrator required)'
    }
    if ($IncludeRecycleBin) {
        $optionalPreview += 'Recycle Bin: permanently empty contents'
    }
    if ($optionalPreview.Count) {
        Write-Host 'Additional selected actions:' -ForegroundColor Cyan
        $optionalPreview | ForEach-Object { Write-Host "  - $_" }
    }
    Write-Warning 'Preview only. Run again with -Apply to delete the reported files.'
} else {
    for ($index = 0; $index -lt $targets.Count; $index++) {
        Remove-CacheTarget -Target $targets[$index] -Measurement $measurements[$index]
    }
}

if ($Apply -and $IncludeDeveloperCaches) {
    Invoke-OptionalCommand -Name 'NuGet HTTP cache' -Command 'dotnet' -Arguments @('nuget', 'locals', 'http-cache', '--clear')
    Invoke-OptionalCommand -Name 'NuGet temporary cache' -Command 'dotnet' -Arguments @('nuget', 'locals', 'temp', '--clear')
    Invoke-OptionalCommand -Name 'npm download cache' -Command 'npm' -Arguments @('cache', 'clean', '--force')
    Invoke-OptionalCommand -Name 'pnpm unreferenced packages' -Command 'pnpm' -Arguments @('store', 'prune')
    Invoke-OptionalCommand -Name 'pip download cache' -Command 'python' -Arguments @('-m', 'pip', 'cache', 'purge')
}

if ($Apply -and $IncludeDockerBuildCache) {
    $dockerAge = "until=$($MinimumAgeDays * 24)h"
    Invoke-OptionalCommand -Name 'Old unused Docker build cache' -Command 'docker' -Arguments @('builder', 'prune', '--force', '--filter', $dockerAge)
    Invoke-OptionalCommand -Name 'Old dangling Docker images' -Command 'docker' -Arguments @('image', 'prune', '--force', '--filter', $dockerAge)
}

if ($Apply -and $IncludeWindowsComponentCleanup) {
    if (-not $isAdministrator) {
        Write-Warning 'Windows component cleanup requires an elevated PowerShell session.'
    } else {
        Invoke-OptionalCommand -Name 'Superseded Windows components' -Command 'Dism.exe' -Arguments @('/Online', '/Cleanup-Image', '/StartComponentCleanup')
    }
}

if ($Apply -and $IncludeRecycleBin) {
    if ($PSCmdlet.ShouldProcess('Recycle Bin', 'Permanently remove its contents')) {
        Clear-RecycleBin -Force -ErrorAction Continue
    }
}

if ($Apply) {
    Write-Host "Removed at least $(Format-ByteSize $removedBytes) from age-qualified files." -ForegroundColor Green
    if ($failedFiles) {
        Write-Warning "$failedFiles files were in use or inaccessible and were left untouched."
    }
}

Write-Warning 'Disk cleanup does not normally reduce RAM usage. Run .\memory-report.ps1 to diagnose memory pressure.'
