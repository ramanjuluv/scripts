# Shared PowerShell profile. Installed by ../install.ps1.

if ($global:ShellcraftProfileLoaded) { return }
$global:ShellcraftProfileLoaded = $true
$global:ScriptsHome = Split-Path -Parent $PSScriptRoot
$env:SCRIPTS_HOME = $global:ScriptsHome

# Expose only descriptively named repository scripts. No native command is
# replaced, and repeated profile loads do not duplicate PATH entries.
$pathSeparator = [IO.Path]::PathSeparator
$pathEntries = @($env:Path -split [regex]::Escape([string]$pathSeparator) |
    Where-Object { $_ })
foreach ($directory in @(
    (Join-Path $global:ScriptsHome 'tools'),
    (Join-Path $global:ScriptsHome 'ps')
)) {
    if ($directory -notin $pathEntries) {
        $pathEntries = @($directory) + $pathEntries
    }
}
$env:Path = $pathEntries -join $pathSeparator
Remove-Variable pathSeparator, pathEntries, directory -ErrorAction SilentlyContinue

function mkcd {
    param([Parameter(Mandatory, Position = 0)] [string]$Path)
    New-Item -ItemType Directory -Path $Path -Force | Out-Null
    Set-Location -Path $Path
}

function croot {
    Set-Location -Path $global:ScriptsHome
}

function touch {
    param(
        [Parameter(Mandatory, Position = 0, ValueFromRemainingArguments)]
        [string[]]$Path
    )

    foreach ($item in $Path) {
        if (Test-Path -LiteralPath $item) {
            (Get-Item -LiteralPath $item).LastWriteTime = Get-Date
        } else {
            New-Item -ItemType File -Path $item -Force | Out-Null
        }
    }
}

function edit {
    param([Parameter(Position = 0)] [string]$Path = '.')
    if (Get-Command code -ErrorAction SilentlyContinue) {
        & code $Path
    } elseif ($env:EDITOR) {
        & $env:EDITOR $Path
    } else {
        Write-Error 'Install the VS Code CLI or set $env:EDITOR.'
    }
}

function edge {
    $candidates = @(
        (Get-Command msedge.exe -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source -ErrorAction SilentlyContinue),
        "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
        "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe",
        "$env:LOCALAPPDATA\Microsoft\Edge\Application\msedge.exe"
    ) | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1

    if (-not $candidates) {
        Write-Error 'Microsoft Edge was not found.'
        return
    }
    Start-Process -FilePath $candidates -ArgumentList $args
}

function chrome {
    $candidates = @(
        (Get-Command chrome.exe -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source -ErrorAction SilentlyContinue),
        "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
        "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
        "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe"
    ) | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1

    if (-not $candidates) {
        Write-Error 'Google Chrome was not found.'
        return
    }
    Start-Process -FilePath $candidates -ArgumentList $args
}

function openhere {
    param([Parameter(Position = 0)] [string]$Path = '.')
    Invoke-Item -Path (Resolve-Path -Path $Path)
}

function which {
    param([Parameter(Mandatory, Position = 0)] [string]$Name)
    Get-Command $Name -All | Select-Object CommandType, Name, Source, Definition
}

function ports {
    if (Get-Command Get-NetTCPConnection -ErrorAction SilentlyContinue) {
        Get-NetTCPConnection -State Listen |
            Sort-Object LocalPort |
            Select-Object LocalAddress, LocalPort, OwningProcess,
                @{Name = 'Process'; Expression = {
                    (Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue).ProcessName
                }}
    } else {
        netstat -ano | Select-String 'LISTENING'
    }
}

function killport {
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Mandatory, Position = 0)]
        [ValidateRange(1, 65535)]
        [int]$Port
    )

    $processIds = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue |
        Select-Object -ExpandProperty OwningProcess -Unique
    if (-not $processIds) {
        Write-Host "Nothing is listening on port $Port."
        return
    }

    foreach ($processId in $processIds) {
        $process = Get-Process -Id $processId -ErrorAction SilentlyContinue
        $name = if ($process) { $process.ProcessName } else { 'unknown' }
        if ($PSCmdlet.ShouldProcess("PID $processId ($name)", "Stop listener on port $Port")) {
            Stop-Process -Id $processId
        }
    }
}

function serve {
    param(
        [Parameter(Position = 0)]
        [ValidateRange(1, 65535)]
        [int]$Port = 8000
    )

    if (Get-Command python -ErrorAction SilentlyContinue) {
        python -m http.server $Port
    } elseif (Get-Command python3 -ErrorAction SilentlyContinue) {
        python3 -m http.server $Port
    } else {
        Write-Error 'Python is required for serve.'
    }
}

function extract {
    param(
        [Parameter(Mandatory, Position = 0)]
        [ValidateScript({ Test-Path $_ -PathType Leaf })]
        [string]$Archive,
        [Parameter(Position = 1)]
        [string]$Destination = '.'
    )

    if ([IO.Path]::GetExtension($Archive) -eq '.zip') {
        Expand-Archive -Path $Archive -DestinationPath $Destination
    } elseif (Get-Command tar.exe -ErrorAction SilentlyContinue) {
        tar.exe -xf $Archive -C $Destination
    } else {
        Write-Error 'This archive needs tar.exe, or use a .zip file.'
    }
}

function reload {
    $global:ShellcraftProfileLoaded = $false
    . $PROFILE.CurrentUserAllHosts
}

function tmuxhelp {
    Get-Content -Path (Join-Path $global:ScriptsHome 'tmux/COMMANDS.md')
}

function shortcuthelp {
    Get-Content -Path (Join-Path $global:ScriptsHome 'SHORTCUTS.md')
}

function devhelp {
    Write-Host 'Shellcraft helpers (nonstandard; see CUSTOMIZATIONS.md)' -ForegroundColor Cyan
    @(
        @('ni FILE', 'PowerShell built-in alias for New-Item'),
        @('touch FILE...', 'create files or update modified time'),
        @('mkcd DIR', 'create a directory and enter it'),
        @('croot', 'jump to this scripts repository'),
        @('edit [PATH]', 'open VS Code or $env:EDITOR'),
        @('edge/chrome [URL]', 'open a browser'),
        @('openhere [PATH]', 'open File Explorer'),
        @('which NAME', 'explain which command will run'),
        @('ports', 'show listening TCP ports and processes'),
        @('killport PORT', 'stop the listener on a port; supports -WhatIf'),
        @('serve [PORT]', 'serve this directory; default port 8000'),
        @('extract ARCHIVE [DIR]', 'extract zip or tar archives'),
        @('reload', 'reload the PowerShell profile'),
        @('tmuxhelp', 'print the tmux key reference'),
        @('shortcuthelp', 'explain optional shortcuts and expansions')
    ) | ForEach-Object { '  {0,-25} {1}' -f $_[0], $_[1] }
    if ($env:SHELLCRAFT_ENABLE_SHORTCUTS -eq '1') {
        Write-Host "`nLearning shortcuts enabled. Each command prints its expansion first." -ForegroundColor Yellow
    } else {
        Write-Host "`nLearning shortcuts disabled. Use full commands while building muscle memory." -ForegroundColor Green
    }
    Write-Host "Full references: $global:ScriptsHome\CHEATSHEET.md and ps\COMMANDS.md"
    Write-Host "Customization inventory: $global:ScriptsHome\CUSTOMIZATIONS.md"
}

$localProfile = Join-Path ([Environment]::GetFolderPath('UserProfile')) '.config/scripts/local.ps1'
if (Test-Path $localProfile) {
    . $localProfile
}
Remove-Variable localProfile -ErrorAction SilentlyContinue

if ($env:SHELLCRAFT_ENABLE_SHORTCUTS -eq '1') {
    . (Join-Path $global:ScriptsHome 'ps/shortcuts.ps1')
}
