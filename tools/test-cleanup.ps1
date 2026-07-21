[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$cleanupScript = Join-Path (Split-Path -Parent $PSScriptRoot) 'ps/clean-c-drive.ps1'
$testRoot = Join-Path ([IO.Path]::GetTempPath()) "shellcraft-cleanup-test-$([guid]::NewGuid())"
$originalTemp = $env:TEMP
$originalLocalAppData = $env:LOCALAPPDATA

try {
    $env:TEMP = Join-Path $testRoot 'Temp'
    $env:LOCALAPPDATA = Join-Path $testRoot 'Local'
    New-Item -ItemType Directory -Force -Path $env:TEMP, $env:LOCALAPPDATA | Out-Null

    $oldFile = New-Item -ItemType File -Path (Join-Path $env:TEMP 'old.tmp')
    $oldFile.LastWriteTime = (Get-Date).AddDays(-10)
    $recentFile = New-Item -ItemType File -Path (Join-Path $env:TEMP 'recent.tmp')

    & $cleanupScript -MinimumAgeDays 7 *> $null
    if (-not (Test-Path -LiteralPath $oldFile.FullName)) {
        throw 'Preview mode unexpectedly removed an old file.'
    }

    & $cleanupScript -MinimumAgeDays 7 -Apply *> $null
    if (Test-Path -LiteralPath $oldFile.FullName) {
        throw 'Apply mode did not remove the age-qualified test file.'
    }
    if (-not (Test-Path -LiteralPath $recentFile.FullName)) {
        throw 'Apply mode unexpectedly removed a recent file.'
    }

    Write-Host 'Cleanup safety test passed.' -ForegroundColor Green
} finally {
    $env:TEMP = $originalTemp
    $env:LOCALAPPDATA = $originalLocalAppData
    if (Test-Path -LiteralPath $testRoot) {
        Remove-Item -LiteralPath $testRoot -Recurse -Force
    }
}
