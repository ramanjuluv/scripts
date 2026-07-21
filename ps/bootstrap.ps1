<#
.SYNOPSIS
    Installs a curated Windows developer CLI baseline with Winget.

.EXAMPLE
    .\bootstrap.ps1 -WhatIf

.EXAMPLE
    .\bootstrap.ps1 -IncludeDesktopApps
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [switch]$IncludeDesktopApps
)

$ErrorActionPreference = 'Continue'
if (-not (Get-Command winget.exe -ErrorAction SilentlyContinue)) {
    throw 'Winget was not found. Install or update Microsoft App Installer first.'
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
}

if ($IncludeDesktopApps) {
    $packages['Microsoft.VisualStudioCode'] = 'Visual Studio Code'
    $packages['Microsoft.WindowsTerminal'] = 'Windows Terminal'
    $packages['Google.Chrome'] = 'Google Chrome'
    $packages['Docker.DockerDesktop'] = 'Docker Desktop'
}

foreach ($package in $packages.GetEnumerator()) {
    $id = $package.Key
    $name = $package.Value

    winget.exe list --id $id --exact --accept-source-agreements *> $null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Already installed: $name" -ForegroundColor DarkGray
        continue
    }

    if ($PSCmdlet.ShouldProcess("$name ($id)", 'Install with Winget')) {
        Write-Host "Installing: $name" -ForegroundColor Cyan
        winget.exe install --id $id --exact --source winget --accept-source-agreements --accept-package-agreements
        if ($LASTEXITCODE -ne 0) {
            Write-Warning "Winget could not install $name (exit code $LASTEXITCODE)."
        }
    }
}

Write-Host 'Bootstrap complete. Restart the terminal, then run devhelp.' -ForegroundColor Green
