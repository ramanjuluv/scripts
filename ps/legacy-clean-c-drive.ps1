<#
.SYNOPSIS
    Guarded version of the repository's original aggressive developer cleanup.

.DESCRIPTION
    Inventories entire application/configuration directories that the original
    cleanup script removed. Preview is the default. Deletion requires -Apply
    and -AcknowledgeDataLoss, and PowerShell confirms each target.

    This is not a cache-only cleaner. It can remove extensions, credentials,
    configuration, package stores, Docker state, and WSL configuration. Prefer
    clean-c-drive.ps1 -All unless you deliberately want to reset these tools.

.EXAMPLE
    .\legacy-clean-c-drive.ps1 -All
    Preview every legacy target without deleting anything.

.EXAMPLE
    .\legacy-clean-c-drive.ps1 -Target Cursor, Sigma
    Preview selected application remnants.

.EXAMPLE
    .\legacy-clean-c-drive.ps1 -Target Cursor -Apply -AcknowledgeDataLoss
    Confirm and remove the selected Cursor data.

.EXAMPLE
    .\legacy-clean-c-drive.ps1 -All -Apply -AcknowledgeDataLoss -WhatIf
    Show every destructive action that full legacy mode would request.
#>
[CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High')]
param(
    [ValidateSet(
        'Cursor',
        'Sigma',
        'PostgreSQL',
        'Docker',
        'WSL',
        'Pnpm',
        'NodeModules',
        'VSCode',
        'UserCache',
        'NuGet'
    )]
    [string[]]$Target = @(),

    [switch]$All,
    [switch]$Apply,
    [switch]$AcknowledgeDataLoss
)

$ErrorActionPreference = 'Continue'
$definitions = [ordered]@{
    Cursor      = @((Join-Path $HOME '.cursor'))
    Sigma       = @(
        (Join-Path $HOME 'Sigma File Manager'),
        (Join-Path $HOME 'sigma'),
        (Join-Path $env:LOCALAPPDATA 'Sigma File Manager'),
        (Join-Path $env:APPDATA 'Sigma File Manager')
    )
    PostgreSQL  = @(
        (Join-Path $HOME 'postgresql_12'),
        (Join-Path $HOME 'postgresql_13'),
        (Join-Path $HOME 'edb_npgsql*'),
        (Join-Path $HOME 'edb_languagepack_*'),
        (Join-Path $HOME 'edb_pgagent_*'),
        (Join-Path $HOME 'edb_slony_*')
    )
    Docker      = @(
        (Join-Path $env:LOCALAPPDATA 'Docker'),
        (Join-Path $HOME '.docker')
    )
    WSL         = @((Join-Path $HOME '.wsl'))
    Pnpm        = @((Join-Path $HOME '.pnpm-store'))
    NodeModules = @((Join-Path $HOME '.node_modules'))
    VSCode      = @((Join-Path $HOME '.vscode'))
    UserCache   = @((Join-Path $HOME '.cache'))
    NuGet       = @((Join-Path $HOME '.nuget'))
}

function Format-ByteSize {
    param([long]$Bytes)
    if ($Bytes -ge 1TB) { return '{0:N2} TB' -f ($Bytes / 1TB) }
    if ($Bytes -ge 1GB) { return '{0:N2} GB' -f ($Bytes / 1GB) }
    if ($Bytes -ge 1MB) { return '{0:N2} MB' -f ($Bytes / 1MB) }
    if ($Bytes -ge 1KB) { return '{0:N2} KB' -f ($Bytes / 1KB) }
    return "$Bytes bytes"
}

function Measure-PathSize {
    param([Parameter(Mandatory)] [string]$Path)
    $item = Get-Item -LiteralPath $Path -Force -ErrorAction SilentlyContinue
    if (-not $item) { return 0L }
    if (-not $item.PSIsContainer) { return [long]$item.Length }
    [long]$sum = 0
    Get-ChildItem -LiteralPath $Path -File -Force -Recurse -ErrorAction SilentlyContinue |
        Where-Object { -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) } |
        ForEach-Object { $sum += $_.Length }
    return $sum
}

if ($All) {
    $Target = @($definitions.Keys)
}

if ($Target.Count -eq 0) {
    Write-Host 'Choose -All or one or more -Target values:' -ForegroundColor Cyan
    $definitions.Keys | ForEach-Object { Write-Host "  $_" }
    return
}

$resolvedTargets = [Collections.Generic.List[object]]::new()
$seen = @{}
foreach ($category in $Target) {
    foreach ($pattern in $definitions[$category]) {
        foreach ($item in (Get-Item -Path $pattern -Force -ErrorAction SilentlyContinue)) {
            if (-not $seen.ContainsKey($item.FullName)) {
                $seen[$item.FullName] = $true
                $bytes = Measure-PathSize -Path $item.FullName
                $resolvedTargets.Add([pscustomobject]@{
                    Category = $category
                    Path     = $item.FullName
                    Bytes    = $bytes
                    Size     = Format-ByteSize $bytes
                })
            }
        }
    }
}

if ($resolvedTargets.Count -eq 0) {
    Write-Host 'None of the selected legacy paths exist.' -ForegroundColor Green
    return
}

$resolvedTargets | Format-Table Category, Size, Path -AutoSize
[long]$totalBytes = ($resolvedTargets | Measure-Object Bytes -Sum).Sum
Write-Warning "Legacy targets contain approximately $(Format-ByteSize $totalBytes)."

if (-not $Apply) {
    Write-Warning 'Preview only. Prefer clean-c-drive.ps1 -All for cache cleanup.'
    Write-Warning 'Legacy deletion requires -Apply -AcknowledgeDataLoss and confirms every target.'
    return
}

if (-not $AcknowledgeDataLoss) {
    throw 'Refusing legacy deletion without -AcknowledgeDataLoss.'
}

foreach ($item in $resolvedTargets) {
    $action = "Permanently remove the entire $($item.Category) path ($($item.Size))"
    if ($PSCmdlet.ShouldProcess($item.Path, $action)) {
        try {
            Remove-Item -LiteralPath $item.Path -Recurse -Force -ErrorAction Stop
            Write-Host "Removed: $($item.Path)" -ForegroundColor Yellow
        } catch {
            Write-Warning "Could not remove $($item.Path): $($_.Exception.Message)"
        }
    }
}
