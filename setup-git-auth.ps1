[CmdletBinding()]
param(
    [switch]$Rollback
)

$ErrorActionPreference = 'Stop'

function Test-Command {
    param([Parameter(Mandatory)][string]$Name)

    return [bool](Get-Command $Name -ErrorAction SilentlyContinue)
}

function Get-LocalGitConfigPath {
    $gitDir = (& git rev-parse --git-dir 2>$null)
    if ($LASTEXITCODE -ne 0 -or -not $gitDir) {
        throw 'Unable to locate this repository Git directory.'
    }

    $gitDir = $gitDir.Trim()
    if (-not [IO.Path]::IsPathRooted($gitDir)) {
        $gitDir = Join-Path $repoRoot $gitDir
    }

    return (Join-Path $gitDir 'config')
}

function Remove-LocalGitHubCredentialSection {
    param([Parameter(Mandatory)][string]$ConfigPath)

    $content = if (Test-Path $ConfigPath) {
        Get-Content -Raw -Path $ConfigPath
    } else {
        ''
    }

    $pattern = '(?ms)^\[credential "https://github\.com"\]\r?\n(?:^[ \t].*(?:\r?\n|$))*'
    return [regex]::Replace($content, $pattern, '')
}

function Set-LocalGitHubCredentialHelper {
    $configPath = Get-LocalGitConfigPath
    $content = Remove-LocalGitHubCredentialSection -ConfigPath $configPath
    $content = $content.TrimEnd("`r", "`n")
    $section = @'
[credential "https://github.com"]
	helper =
	helper = !gh auth git-credential
'@

    if ($content) {
        $content = "$content`n$section`n"
    } else {
        $content = "$section`n"
    }

    Set-Content -Path $configPath -Value $content -NoNewline
}

function Remove-LocalGitHubCredentialHelper {
    $configPath = Get-LocalGitConfigPath
    $content = Remove-LocalGitHubCredentialSection -ConfigPath $configPath
    Set-Content -Path $configPath -Value $content -NoNewline
}

if (-not (Test-Command git)) {
    throw 'Required command not found: git'
}

$repoRoot = (& git rev-parse --show-toplevel 2>$null)
if ($LASTEXITCODE -ne 0 -or -not $repoRoot) {
    throw 'Run this from inside the scripts repository.'
}

$repoRoot = $repoRoot.Trim()
if ((Split-Path -Leaf $repoRoot) -ne 'scripts') {
    throw "Refusing to run outside a repository named scripts: $repoRoot"
}

Set-Location $repoRoot

$remoteUrl = (& git remote get-url origin 2>$null)
if ($LASTEXITCODE -ne 0 -or -not $remoteUrl) {
    throw 'This repository has no origin remote.'
}

$remoteUrl = $remoteUrl.Trim()
if ($remoteUrl -notmatch '^https?://github\.com/') {
    throw "Refusing to configure non-GitHub HTTPS remote: $remoteUrl"
}

if ($Rollback) {
    Remove-LocalGitHubCredentialHelper
    Write-Host 'Removed repository-local GitHub credential helper override.'
    exit 0
}

if (-not (Test-Command gh)) {
    throw 'Required command not found: gh'
}

& gh auth status *> $null
if ($LASTEXITCODE -ne 0) {
    throw 'GitHub CLI is not authenticated. Run: gh auth login'
}

Set-LocalGitHubCredentialHelper

Write-Host 'Repository-local credential helper configuration:'
& git config --local --show-origin --get-all 'credential.https://github.com.helper'
