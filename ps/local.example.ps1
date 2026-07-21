# Copy to ~/.config/scripts/local.ps1 and customize it.
# This is sourced after the shared profile, so local definitions can override it.

$env:PROJECTS_HOME = Join-Path $HOME 'projects'
$env:EDITOR = 'code'

function cprojects { Set-Location $env:PROJECTS_HOME }
# function cwork { Set-Location 'D:\work' }

# Add a personal tools directory if it exists.
# $personalBin = Join-Path $HOME '.local\bin'
# if (Test-Path $personalBin) { $env:Path = "$personalBin;$env:Path" }

# Optional modern prompt/navigation tools (installed by bootstrap.ps1).
# if (Get-Command starship -ErrorAction SilentlyContinue) { Invoke-Expression (&starship init powershell) }
# if (Get-Command zoxide -ErrorAction SilentlyContinue) { Invoke-Expression (& { (zoxide init powershell | Out-String) }) }
