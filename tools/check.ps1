[CmdletBinding()]
param(
    [switch]$SkipBehaviorTests
)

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

$savedPath = $env:Path
$savedScriptsHome = $env:SCRIPTS_HOME
$savedShortcutSetting = $env:SHELLCRAFT_ENABLE_SHORTCUTS
$global:ShellcraftProfileLoaded = $false
try {
    $env:SHELLCRAFT_ENABLE_SHORTCUTS = '0'
    . (Join-Path $repoRoot 'ps/profile.ps1')
    if (-not (Get-Command mkcd -CommandType Function -ErrorAction SilentlyContinue)) {
        throw 'PowerShell profile did not define mkcd.'
    }
    if (Get-Command gs -CommandType Function -ErrorAction SilentlyContinue) {
        throw 'Optional Git shortcut gs was enabled by default.'
    }
    $profilePathEntries = @($env:Path -split [regex]::Escape([string][IO.Path]::PathSeparator))
    foreach ($requiredPath in @((Join-Path $repoRoot 'ps'), (Join-Path $repoRoot 'tools'))) {
        if (($profilePathEntries | Where-Object { $_ -eq $requiredPath }).Count -ne 1) {
            throw "Profile PATH entry was missing or duplicated: $requiredPath"
        }
    }
} finally {
    $env:Path = $savedPath
    $env:SCRIPTS_HOME = $savedScriptsHome
    $env:SHELLCRAFT_ENABLE_SHORTCUTS = $savedShortcutSetting
    $global:ShellcraftProfileLoaded = $false
}
Write-Host 'PowerShell profile behavior checks passed.' -ForegroundColor Green

$installerTestRoot = Join-Path ([IO.Path]::GetTempPath()) ("shellcraft-install-{0}" -f [guid]::NewGuid())
try {
    New-Item -ItemType Directory -Path $installerTestRoot | Out-Null
    $testProfile = Join-Path $installerTestRoot 'profile.ps1'
    Set-Content -Path $testProfile -Value '# existing profile setting'
    & (Join-Path $repoRoot 'install.ps1') -ProfilePath $testProfile -SkipEnvironment
    & (Join-Path $repoRoot 'install.ps1') -ProfilePath $testProfile -SkipEnvironment
    $blockCount = (Select-String -Path $testProfile -SimpleMatch '# >>> shellcraft scripts >>>').Count
    if ($blockCount -ne 1) {
        throw "PowerShell installer created $blockCount managed blocks instead of one."
    }
} finally {
    if (Test-Path $installerTestRoot) {
        Remove-Item -LiteralPath $installerTestRoot -Recurse -Force
    }
}
Write-Host 'PowerShell installer idempotency check passed.' -ForegroundColor Green

if (-not $SkipBehaviorTests) {
    & (Join-Path $PSScriptRoot 'test-cleanup.ps1')
}
