<#
.SYNOPSIS
    Installs a curated Windows developer CLI baseline with Winget.

.EXAMPLE
    .\bootstrap.ps1 -WhatIf

.EXAMPLE
    .\bootstrap.ps1 -IncludeDesktopApps

.EXAMPLE
    .\bootstrap.ps1 -Interactive

.EXAMPLE
    .\bootstrap.ps1 -IncludeDockerDesktop -WhatIf

.EXAMPLE
    .\bootstrap.ps1 -IncludeDockerDesktop -AllowDockerDesktopWithWslDocker -AcceptDockerDesktopInstall
    Deliberately installs Docker Desktop even when Docker is found inside WSL.
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [switch]$IncludeDesktopApps,
    [switch]$IncludeChrome,
    [switch]$IncludeDockerDesktop,
    [switch]$AllowDockerDesktopWithWslDocker,
    [switch]$AcceptDockerDesktopInstall,
    [switch]$IncludeAITools,
    [switch]$Interactive
)

$ErrorActionPreference = 'Continue'
if (-not (Get-Command winget.exe -ErrorAction SilentlyContinue)) {
    throw 'Winget was not found. Install or update Microsoft App Installer first.'
}

function Read-YesNo {
    param([Parameter(Mandatory)] [string]$Question)
    $answer = Read-Host "$Question [y/N]"
    return $answer -match '^(?i:y|yes)$'
}

$dockerConfirmedInGuidedMode = $false
if ($Interactive) {
    if (-not $PSBoundParameters.ContainsKey('IncludeDesktopApps')) {
        $IncludeDesktopApps = Read-YesNo 'Install VS Code, Windows Terminal, and PowerToys?'
    }
    if (-not $PSBoundParameters.ContainsKey('IncludeChrome')) {
        $IncludeChrome = Read-YesNo 'Install Google Chrome? (Windows already includes Edge)'
    }
    if (-not $PSBoundParameters.ContainsKey('IncludeDockerDesktop')) {
        $IncludeDockerDesktop = Read-YesNo 'Install Docker Desktop? Skip this when Docker Engine in WSL is sufficient'
        $dockerConfirmedInGuidedMode = $IncludeDockerDesktop
    }
    if (-not $PSBoundParameters.ContainsKey('IncludeAITools')) {
        $IncludeAITools = Read-YesNo 'Install Ollama for Windows?'
    }
}

function Test-WslDockerCli {
    if (-not (Get-Command wsl.exe -ErrorAction SilentlyContinue)) { return $false }
    try {
        & wsl.exe --exec sh -lc 'command -v docker >/dev/null 2>&1' *> $null
        return $LASTEXITCODE -eq 0
    } catch {
        return $false
    }
}

if ($IncludeDockerDesktop) {
    if ((Test-WslDockerCli) -and -not $AllowDockerDesktopWithWslDocker) {
        Write-Warning @'
Docker is already available inside the default WSL distribution. Docker Desktop
was skipped. To deliberately keep both engines, rerun with
-IncludeDockerDesktop -AllowDockerDesktopWithWslDocker and confirm the prompt.
'@
        $IncludeDockerDesktop = $false
    } elseif (-not $dockerConfirmedInGuidedMode -and -not $AcceptDockerDesktopInstall) {
        $IncludeDockerDesktop = Read-YesNo 'Final confirmation: install Docker Desktop for Windows?'
    }
}

$packages = [ordered]@{
    'Microsoft.PowerShell'       = 'PowerShell 7'
    'Git.Git'                    = 'Git'
    'BurntSushi.ripgrep.MSVC'    = 'ripgrep'
    'sharkdp.fd'                 = 'fd'
    'junegunn.fzf'               = 'fzf'
    'sharkdp.bat'                = 'bat'
    'jqlang.jq'                  = 'jq'
    'eza-community.eza'          = 'eza'
    'ajeetdsouza.zoxide'         = 'zoxide'
    'GitHub.cli'                 = 'GitHub CLI'
    'Starship.Starship'          = 'Starship'
    'gerardog.gsudo'             = 'gsudo'
}

if ($IncludeDesktopApps) {
    $packages['Microsoft.VisualStudioCode'] = 'Visual Studio Code'
    $packages['Microsoft.WindowsTerminal'] = 'Windows Terminal'
    $packages['Microsoft.PowerToys'] = 'Microsoft PowerToys'
}

if ($IncludeChrome) {
    $packages['Google.Chrome'] = 'Google Chrome'
}

if ($IncludeDockerDesktop) {
    $packages['Docker.DockerDesktop'] = 'Docker Desktop'
}

if ($IncludeAITools) {
    $packages['Ollama.Ollama'] = 'Ollama'
}

$commandDetection = @{
    'Microsoft.PowerShell'       = @('pwsh.exe')
    'Git.Git'                    = @('git.exe')
    'BurntSushi.ripgrep.MSVC'    = @('rg.exe')
    'sharkdp.fd'                 = @('fd.exe')
    'junegunn.fzf'               = @('fzf.exe')
    'sharkdp.bat'                = @('bat.exe')
    'jqlang.jq'                  = @('jq.exe')
    'eza-community.eza'          = @('eza.exe')
    'ajeetdsouza.zoxide'         = @('zoxide.exe')
    'GitHub.cli'                 = @('gh.exe')
    'Starship.Starship'          = @('starship.exe')
    'gerardog.gsudo'             = @('gsudo.exe')
    'Microsoft.VisualStudioCode' = @('code.cmd', 'code.exe')
    'Microsoft.WindowsTerminal'  = @('wt.exe')
    'Google.Chrome'              = @('chrome.exe')
    'Docker.DockerDesktop'       = @('Docker Desktop.exe')
    'Ollama.Ollama'              = @('ollama.exe')
}

$pathDetection = @{
    'Microsoft.PowerToys' = @(
        "$env:ProgramFiles\PowerToys\PowerToys.exe",
        "$env:LOCALAPPDATA\PowerToys\PowerToys.exe"
    )
    'Google.Chrome' = @(
        "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
        "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
        "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe"
    )
    'Docker.DockerDesktop' = @(
        "$env:ProgramFiles\Docker\Docker\Docker Desktop.exe"
    )
    'Ollama.Ollama' = @(
        "$env:LOCALAPPDATA\Programs\Ollama\ollama.exe",
        "$env:ProgramFiles\Ollama\ollama.exe"
    )
}

function Test-PackageInstalled {
    param([Parameter(Mandatory)] [string]$Id)

    foreach ($commandName in @($commandDetection[$Id])) {
        if ($commandName -and (Get-Command $commandName -ErrorAction SilentlyContinue)) {
            return $true
        }
    }
    foreach ($candidatePath in @($pathDetection[$Id])) {
        if ($candidatePath -and (Test-Path -LiteralPath $candidatePath -PathType Leaf)) {
            return $true
        }
    }

    $listOutput = (& winget.exe list --id $Id --exact --accept-source-agreements 2>&1 | Out-String)
    return $LASTEXITCODE -eq 0 -and $listOutput -match [regex]::Escape($Id)
}

foreach ($package in $packages.GetEnumerator()) {
    $id = $package.Key
    $name = $package.Value

    if (Test-PackageInstalled -Id $id) {
        Write-Host "Already installed: $name" -ForegroundColor DarkGray
        continue
    }

    if ($PSCmdlet.ShouldProcess("$name ($id)", 'Install with Winget')) {
        Write-Host "Installing: $name" -ForegroundColor Cyan
        winget.exe install --id $id --exact --source winget --no-upgrade --accept-source-agreements --accept-package-agreements
        if ($LASTEXITCODE -ne 0) {
            Write-Warning "Winget could not install $name (exit code $LASTEXITCODE)."
        }
    }
}

Write-Host 'Bootstrap complete. Restart the terminal, then run devhelp.' -ForegroundColor Green
