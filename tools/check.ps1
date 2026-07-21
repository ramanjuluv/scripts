[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$parseFailed = $false

Write-Host 'Checking PowerShell syntax...'
Get-ChildItem -Path $repoRoot -Filter '*.ps1' -File -Recurse | ForEach-Object {
    $tokens = $null
    $errors = $null
    [void][Management.Automation.Language.Parser]::ParseFile(
        $_.FullName,
        [ref]$tokens,
        [ref]$errors
    )
    if ($errors) {
        $parseFailed = $true
        $errors | ForEach-Object { Write-Error -ErrorAction Continue $_ }
    }
}

if ($parseFailed) { throw 'PowerShell syntax checks failed.' }
Write-Host 'PowerShell syntax checks passed.' -ForegroundColor Green
