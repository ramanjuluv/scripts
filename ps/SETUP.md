# PowerShell developer setup

Use PowerShell 7 (`pwsh`) for current cross-platform PowerShell. Windows
PowerShell 5.1 (`powershell.exe`) remains part of Windows for compatibility and
has a separate profile.

## Install and inspect

```powershell
winget install --id Microsoft.PowerShell --source winget
pwsh
$PSVersionTable
$PROFILE | Format-List * -Force
Get-ExecutionPolicy -List
Get-Module -ListAvailable
```

Install this repo’s all-hosts profile loader and user PATH entries:

```powershell
Set-Location D:\scripts
.\install.ps1 -WhatIf
.\install.ps1
```

The installer does not weaken execution policy. If Windows blocks locally
created scripts, inspect the policy and use the least broad change appropriate
for your organization rather than setting `Unrestricted` globally:

```powershell
Get-Help about_Execution_Policies
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -WhatIf
```

## Native discovery and help

```powershell
Get-Command *process*
Get-Command git -All
Get-Help Get-Process
Get-Help Get-Process -Examples
Get-Help about_Arrays
Get-Member -InputObject (Get-Process | Select-Object -First 1)
Show-Command Get-ChildItem
```

PowerShell passes objects through pipelines. Filter properties rather than
parsing formatted text:

```powershell
Get-Process |
    Where-Object WorkingSet64 -gt 500MB |
    Sort-Object WorkingSet64 -Descending |
    Select-Object Name, Id, WorkingSet64
```

## Profile discipline and modules

- Keep the profile fast and deterministic.
- Put reusable commands in `.ps1` scripts or modules, not large profile blocks.
- Use full cmdlet names in saved scripts; aliases such as `gci` are interactive
  conveniences and less readable on another machine.
- Inspect additions with `Get-Command NAME -All` and `Get-Alias`.
- Find/install modules with `Find-Module` and `Install-Module -Scope CurrentUser`;
  read the publisher and repository before trusting code.

PSReadLine supplies history and command-line editing in normal interactive
PowerShell 7 sessions:

```powershell
Get-Module PSReadLine
Get-PSReadLineOption
Get-PSReadLineKeyHandler
Get-Help Set-PSReadLineOption -Examples
Set-PSReadLineOption -PredictionSource History  # optional session/profile setting
```

This repo does not change PSReadLine keys or install a prompt theme. Official
PowerShell documentation: <https://learn.microsoft.com/powershell/>.
