# Optional learning shortcuts. Enable in ~/.config/scripts/local.ps1 with:
# $env:SHELLCRAFT_ENABLE_SHORTCUTS = '1'

if ($global:ShellcraftShortcutsLoaded) { return }
$global:ShellcraftShortcutsLoaded = $true

function Show-ShortcutExpansion {
    param(
        [Parameter(Mandatory)] [string]$Command,
        [object[]]$Arguments = @()
    )
    $suffix = if ($Arguments.Count) { ' ' + ($Arguments -join ' ') } else { '' }
    Write-Host "-> $Command$suffix" -ForegroundColor DarkGray
}

function ll {
    Show-ShortcutExpansion 'Get-ChildItem' $args
    Get-ChildItem @args
}

function la {
    Show-ShortcutExpansion 'Get-ChildItem -Force' $args
    Get-ChildItem -Force @args
}

function gs {
    Show-ShortcutExpansion 'git status --short --branch' $args
    git status --short --branch @args
}

function ga {
    Show-ShortcutExpansion 'git add' $args
    git add @args
}

function gcm {
    Show-ShortcutExpansion 'git commit' $args
    git commit @args
}

function gd {
    Show-ShortcutExpansion 'git diff' $args
    git diff @args
}

function glg {
    Show-ShortcutExpansion 'git log --graph --decorate --oneline --all -20' $args
    git log --graph --decorate --oneline --all -20 @args
}

function gco {
    Show-ShortcutExpansion 'git switch' $args
    git switch @args
}
