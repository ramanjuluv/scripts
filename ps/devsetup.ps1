<#
.SYNOPSIS
    Opens a repeatable Windows development workspace.

.EXAMPLE
    .\devsetup.ps1 D:\work\my-api -Docker -Browser edge

.EXAMPLE
    .\devsetup.ps1 . -NoBrowser -WhatIf
#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Position = 0)]
    [string]$ProjectPath = (Get-Location).Path,

    [ValidateSet('edge', 'chrome')]
    [string]$Browser = 'edge',

    [string]$Url = 'http://localhost:3000',

    [switch]$Docker,
    [switch]$NoBrowser
)

$ErrorActionPreference = 'Stop'
$project = Resolve-Path -Path $ProjectPath -ErrorAction Stop

function Start-WorkspaceApp {
    param(
        [Parameter(Mandatory)] [string]$FilePath,
        [string[]]$ArgumentList = @()
    )
    $description = if ($ArgumentList) { "$FilePath $($ArgumentList -join ' ')" } else { $FilePath }
    if ($PSCmdlet.ShouldProcess($description, 'Start application')) {
        Start-Process -FilePath $FilePath -ArgumentList $ArgumentList -WorkingDirectory $project
    }
}

if ($Docker -and -not (Get-Process 'Docker Desktop' -ErrorAction SilentlyContinue)) {
    $dockerDesktop = Join-Path $env:ProgramFiles 'Docker\Docker\Docker Desktop.exe'
    if (Test-Path $dockerDesktop) {
        Start-WorkspaceApp -FilePath $dockerDesktop
    } else {
        Write-Warning "Docker Desktop was requested but was not found at $dockerDesktop"
    }
}

if (-not (Get-Command code -ErrorAction SilentlyContinue)) {
    throw 'The VS Code command-line launcher (`code`) was not found on PATH.'
}
Start-WorkspaceApp -FilePath 'code' -ArgumentList @($project.Path)

if (-not $NoBrowser) {
    $browserExecutable = if ($Browser -eq 'edge') { 'msedge.exe' } else { 'chrome.exe' }
    if (Get-Command $browserExecutable -ErrorAction SilentlyContinue) {
        Start-WorkspaceApp -FilePath $browserExecutable -ArgumentList @($Url)
    } else {
        Write-Warning "$Browser was requested but $browserExecutable was not found on PATH."
    }
}

Write-Host "Development workspace opened: $project" -ForegroundColor Green
