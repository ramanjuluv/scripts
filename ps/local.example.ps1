# Copy to ~/.config/scripts/local.ps1 and customize it.
# This is sourced after the shared profile, so local definitions can override it.

$env:PROJECTS_HOME = Join-Path $HOME 'projects'
$env:EDITOR = 'code'

# Short abbreviations are off by default. If you enable them, each Git/listing
# shortcut prints its full expansion before running. See SHORTCUTS.md.
# $env:SHELLCRAFT_ENABLE_SHORTCUTS = '1'

# Prefer the standard command while learning:
# Set-Location $env:PROJECTS_HOME

# Add a personal tools directory if it exists.
# $personalBin = Join-Path $HOME '.local\bin'
# if (Test-Path $personalBin) { $env:Path = "$personalBin;$env:Path" }
# See ENVIRONMENT.md for duplicate-safe persistent PATH examples.

# Optional modern prompt/navigation tools (installed by bootstrap.ps1).
# if (Get-Command starship -ErrorAction SilentlyContinue) { Invoke-Expression (&starship init powershell) }
# if (Get-Command zoxide -ErrorAction SilentlyContinue) { Invoke-Expression (& { (zoxide init powershell | Out-String) }) }
