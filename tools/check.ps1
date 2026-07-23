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

$wingetUpdateScript = Get-Content -Raw -Path (Join-Path $repoRoot 'ps/update-winget-apps.ps1')
if ($wingetUpdateScript -notmatch '(?s)winget\.exe\s+export.*--ignore-warnings') {
    throw 'Winget inventory export must suppress expected unmatched-app warnings.'
}
if ($wingetUpdateScript -notmatch "'upgrade'\s*\r?\n\s*'--all'") {
    throw 'Winget update script no longer targets all eligible previewed upgrades.'
}
Write-Host 'Winget update flow checks passed.' -ForegroundColor Green

if (-not $SkipBehaviorTests) {
    $savedTestPath = $env:Path
    $savedProgramFiles = $env:ProgramFiles
    $savedProgramFilesX86 = ${env:ProgramFiles(x86)}
    $savedLocalAppData = $env:LOCALAPPDATA
    $existingWingetFunction = Get-Item Function:\winget.exe -ErrorAction SilentlyContinue
    $existingWslFunction = Get-Item Function:\wsl.exe -ErrorAction SilentlyContinue
    $mockRoot = Join-Path ([IO.Path]::GetTempPath()) ("shellcraft-bootstrap-{0}" -f [guid]::NewGuid())
    $global:ShellcraftMockWingetInstalls = @()
    try {
        New-Item -ItemType Directory -Path $mockRoot | Out-Null
        $env:Path = ''
        $env:ProgramFiles = $mockRoot
        ${env:ProgramFiles(x86)} = $mockRoot
        $env:LOCALAPPDATA = $mockRoot

        function winget.exe {
            if ($args[0] -eq 'list') {
                $id = $args[2]
                if ($id -eq 'Docker.DockerDesktop') {
                    $global:LASTEXITCODE = 1
                    return
                }
                $global:LASTEXITCODE = 0
                $id
                return
            }
            if ($args[0] -eq 'install') {
                $global:ShellcraftMockWingetInstalls += $args[2]
                $global:LASTEXITCODE = 0
                return
            }
            throw "Unexpected mocked Winget operation: $($args -join ' ')"
        }
        function wsl.exe { $global:LASTEXITCODE = 0 }

        $bootstrap = Join-Path $repoRoot 'ps/bootstrap.ps1'
        $guardOutput = (& $bootstrap -IncludeDockerDesktop *>&1 | Out-String)
        if ($global:ShellcraftMockWingetInstalls.Count -ne 0) {
            throw 'Docker Desktop installation was attempted despite WSL Docker detection.'
        }
        if ($guardOutput -notmatch 'Docker is already available inside') {
            throw 'Docker Desktop WSL safety warning was not emitted.'
        }

        & $bootstrap -IncludeDockerDesktop -AllowDockerDesktopWithWslDocker -AcceptDockerDesktopInstall *> $null
        if ($global:ShellcraftMockWingetInstalls -notcontains 'Docker.DockerDesktop') {
            throw 'The explicit dual-engine Docker Desktop override was ignored.'
        }
    } finally {
        Remove-Item Function:\winget.exe -ErrorAction SilentlyContinue
        Remove-Item Function:\wsl.exe -ErrorAction SilentlyContinue
        if ($existingWingetFunction) {
            Set-Item Function:\winget.exe -Value $existingWingetFunction.ScriptBlock
        }
        if ($existingWslFunction) {
            Set-Item Function:\wsl.exe -Value $existingWslFunction.ScriptBlock
        }
        $env:Path = $savedTestPath
        $env:ProgramFiles = $savedProgramFiles
        ${env:ProgramFiles(x86)} = $savedProgramFilesX86
        $env:LOCALAPPDATA = $savedLocalAppData
        if (Test-Path $mockRoot) {
            Remove-Item -LiteralPath $mockRoot -Recurse -Force
        }
        Remove-Variable ShellcraftMockWingetInstalls -Scope Global -ErrorAction SilentlyContinue
    }
    Write-Host 'Docker Desktop WSL safety check passed.' -ForegroundColor Green

    & (Join-Path $PSScriptRoot 'test-cleanup.ps1')
}
