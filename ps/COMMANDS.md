# PowerShell field guide

PowerShell works with .NET objects rather than passing only text. Explore those
objects with `Get-Member` and select just the properties you want.

## Learn these first

```powershell
Get-Location                         # current directory (pwd also works)
Get-ChildItem -Force                 # files, including hidden (ls also works)
Set-Location C:\work                 # change directory (cd also works)
New-Item notes.md                    # create an item (ni is the built-in alias)
New-Item src -ItemType Directory     # create a directory
Copy-Item source destination         # copy (cp also works)
Move-Item old new                    # move/rename (mv also works)
Remove-Item file                     # remove (rm also works)
Remove-Item folder -Recurse -WhatIf  # preview recursive removal
Get-Content file                     # read a file (cat also works)
Get-Content app.log -Wait            # follow a log
```

## Discover PowerShell

```powershell
Get-Command *process*                # find commands by concept
Get-Help Get-Process -Examples       # practical examples
Get-Help Remove-Item -Online         # official online help
Get-Alias                            # see built-in aliases
Get-Alias ni                         # discover the command behind an alias
Get-Process | Get-Member             # inspect the pipeline object type
Get-Command code -All                # see every matching command
```

Use full command names in scripts because they are self-documenting. Short
aliases are excellent at an interactive prompt.

## Inspect paths and files

```powershell
Test-Path -LiteralPath .\notes.md
Get-Item -LiteralPath .\notes.md | Format-List *
Resolve-Path .\notes.md
Get-ChildItem -File -Recurse
Get-FileHash .\download.zip -Algorithm SHA256
Get-Acl .\notes.md
```

Use `-LiteralPath` when brackets or wildcard characters are part of a real
filename. Prefer `Join-Path` and `Resolve-Path` over manual string concatenation.

## Object pipelines

```powershell
Get-Process |
    Where-Object CPU -gt 10 |
    Sort-Object CPU -Descending |
    Select-Object -First 10 Name, Id, CPU

Get-ChildItem -File -Recurse |
    Where-Object Length -gt 10MB |
    Sort-Object Length -Descending |
    Select-Object FullName, Length

Get-Content app.log |
    Select-String 'error|warning' |
    Select-Object LineNumber, Line
```

Common pipeline operations:

```powershell
Get-Process | Measure-Object WorkingSet64 -Sum -Average
Get-Service | Group-Object Status
Get-ChildItem -File | ForEach-Object { $_.FullName }
Get-Process | Sort-Object CPU -Descending | Select-Object -First 10
Get-Process | Where-Object Name -Like '*code*'
```

`Format-Table` and `Format-List` are display endpoints. Keep them at the end of
a pipeline; commands after formatting receive formatting objects rather than
the original process, file, or service objects.

## Variables and common data

```powershell
$name = 'api'                       # ordinary variable
$env:NODE_ENV = 'development'       # environment variable for this process
@('one', 'two', 'three')            # array
@{ Name = 'api'; Port = 3000 }       # hashtable
[pscustomobject]@{ Name='api'; Up=$true } # custom object
"Name: $name"                       # interpolated string
'Literal $name'                     # literal string
```

## JSON, CSV, and web data

```powershell
$data = Get-Content .\config.json -Raw | ConvertFrom-Json
$data.name
$data | ConvertTo-Json -Depth 10 | Set-Content .\config.new.json
Import-Csv .\users.csv | Where-Object Enabled -EQ 'true'
Get-Process | Select-Object Name, Id, CPU | Export-Csv .\processes.csv -NoTypeInformation
Invoke-RestMethod https://api.example.com/status
```

Use `Invoke-RestMethod` when you want parsed JSON/XML objects and
`Invoke-WebRequest` when response headers, links, or raw content matter.

## Processes, network, and system

```powershell
Get-Process                         # process snapshot
Get-Process node                    # processes by name
Stop-Process -Id 123 -WhatIf        # preview a stop
Get-NetTCPConnection -State Listen  # listening TCP ports
Get-Volume                          # storage volumes
Get-ComputerInfo                    # system information
Invoke-WebRequest https://example.com
Test-NetConnection example.com -Port 443
```

```powershell
Get-Service
Get-Service ssh-agent
Start-Service ssh-agent -WhatIf
Get-WinEvent -LogName System -MaxEvents 20
Get-Job
Start-Job { Get-Date }
Receive-Job -Id 1 -Wait -AutoRemoveJob
Get-History
Invoke-History 12
```

Services, jobs, and process termination can affect other work. Inspect first
and use `-WhatIf` whenever the cmdlet supports it.

## Reliable script habits

```powershell
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]
    [string]$Path
)

$ErrorActionPreference = 'Stop'
if (-not (Test-Path $Path)) { throw "Not found: $Path" }
```

- Use approved `Verb-Noun` names for reusable functions.
- Use `Join-Path` instead of manually concatenating paths.
- Use `-LiteralPath` when a filename may contain `[` or `]`.
- Add `-WhatIf` support to commands that delete or stop things.
- Prefer `Write-Verbose` for diagnostics and `Write-Output` for pipeline data.
- Never parse formatted table output when you can access object properties.
- Use `try`/`catch` with `-ErrorAction Stop` when failure must stop a workflow.
- Use `$LASTEXITCODE` for external programs and `$?` for the previous pipeline.

The official help system is the fastest teacher: start with
`Get-Help about_*`, especially `about_Arrays`, `about_Hash_Tables`,
`about_Functions`, `about_Quoting_Rules`, and `about_Try_Catch_Finally`.

## Learning policy

Use full cmdlet and Git names in scripts and while building muscle memory.
PowerShell's built-in aliases are part of interactive use, but `Get-Alias ni`
should become as familiar as `ni`. This toolkit's extra abbreviations are
disabled by default; run `shortcuthelp` to inspect the optional layer and every
full expansion.
