<#
.SYNOPSIS
    Previews or applies available Winget package upgrades.

.DESCRIPTION
    Lists upgrades by default. -Apply exports an inventory snapshot and then
    upgrades packages. Native Winget exit codes are checked explicitly because
    a failed executable does not automatically trigger PowerShell catch blocks.
    Expected export warnings for installed apps that Winget cannot map to a
    source are suppressed; they are unrelated to the eligible upgrade list.

.EXAMPLE
    .\update-winget-apps.ps1
    List available upgrades without changing packages.

.EXAMPLE
    .\update-winget-apps.ps1 -Apply
    Export the current inventory and silently apply known-version upgrades.

.EXAMPLE
    .\update-winget-apps.ps1 -Apply -Interactive
    Allow package installers to show their user interface.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [switch]$Apply,
    [switch]$IncludeUnknown,
    [switch]$Interactive
)

$ErrorActionPreference = 'Stop'
if (-not (Get-Command winget.exe -ErrorAction SilentlyContinue)) {
    throw 'Winget was not found. Install or update Microsoft App Installer first.'
}

Write-Host 'Checking for Winget upgrades...' -ForegroundColor Cyan
winget.exe upgrade --accept-source-agreements
if ($LASTEXITCODE -ne 0) {
    throw "Winget could not list upgrades (exit code $LASTEXITCODE)."
}

if (-not $Apply) {
    Write-Warning 'Preview only. Run again with -Apply to install the listed upgrades.'
    return
}

$upgradeArguments = @(
    'upgrade'
    '--all'
    '--accept-source-agreements'
    '--accept-package-agreements'
)
if (-not $Interactive) { $upgradeArguments += @('--silent', '--disable-interactivity') }
if ($IncludeUnknown) { $upgradeArguments += '--include-unknown' }

if ($PSCmdlet.ShouldProcess('all eligible Winget packages', "winget $($upgradeArguments -join ' ')")) {
    $stateDirectory = Join-Path $HOME '.local\state\shellcraft'
    New-Item -ItemType Directory -Path $stateDirectory -Force | Out-Null
    $inventoryPath = Join-Path $stateDirectory "winget-before-$(Get-Date -Format 'yyyyMMdd-HHmmss').json"

    winget.exe export --output $inventoryPath --include-versions --ignore-warnings --disable-interactivity --accept-source-agreements
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Package inventory export failed (exit code $LASTEXITCODE); upgrades will continue."
    } else {
        Write-Host "Saved package inventory: $inventoryPath" -ForegroundColor DarkGray
    }

    winget.exe @upgradeArguments
    if ($LASTEXITCODE -ne 0) {
        throw "One or more Winget upgrades failed (exit code $LASTEXITCODE). Review the output above."
    }
    Write-Host 'Winget upgrades completed.' -ForegroundColor Green
}
