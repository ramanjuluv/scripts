# gsudo cheat sheet — Windows elevation

`gsudo` runs a Windows command with elevated permissions through UAC. It is not
the same as Linux `sudo`: inside WSL, use native `sudo` for Linux root and
`gsudo` only when the Windows process itself must be elevated.

## Install and inspect

```powershell
winget install --id gerardog.gsudo --exact
gsudo --version
gsudo status
gsudo --help
```

The installer may also expose a `sudo` alias. This repository uses the explicit
name `gsudo` so Windows elevation is never confused with Unix `sudo`.

## Core usage

```powershell
gsudo                              # elevate the current shell
gsudo Get-Process                  # elevate one command
gsudo notepad $env:windir\System32\drivers\etc\hosts
gsudo -n                           # elevated shell in a new window
```

PowerShell script blocks preserve PowerShell parsing more reliably:

```powershell
gsudo { Get-ChildItem C:\Windows\Temp -Force }
gsudo { Get-Service | Where-Object Status -eq 'Running' }

$serviceName = 'wuauserv'
gsudo { Get-Service $args[0] } -args $serviceName
```

The elevated command runs in a different process. Parent-scope variables are
not automatically available; pass values explicitly with `-args`.

Run a script elevated without loading personal profiles:

```powershell
gsudo pwsh -NoProfile -File .\ps\clean-c-drive.ps1 -All
gsudo pwsh -NoProfile -File .\ps\clean-c-drive.ps1 -All -Apply -WhatIf
```

## UAC credential cache

The default `Explicit` cache mode shows UAC for each elevation unless you start
a cache session manually:

```powershell
gsudo cache on
gsudo cache off
gsudo -k                           # stop all cached credential sessions
gsudo config CacheMode Explicit   # default behavior
gsudo config CacheMode Auto       # first elevation starts a timed cache
gsudo config CacheMode Disabled   # forbid credential caching
gsudo config
```

Caching is convenient but increases risk: another process able to manipulate
the permitted shell may exploit an active cache to elevate without a new UAC
prompt. Prefer `Explicit`, use `cache on` only for a short administration
session, and finish with `gsudo -k`.

## WSL distinction

```bash
sudo apt-get update                 # Linux root inside this distribution
gsudo mkdir /mnt/c/Windows/example  # elevate the WSL process through Windows UAC
gsudo -d notepad.exe C:/Windows/System32/drivers/etc/hosts
```

`-d` / `--direct` skips shell detection and treats the target as a Windows CMD
command. Check the exit status normally:

```bash
if gsudo command; then
  printf 'elevated command succeeded\n'
else
  printf 'elevated command failed: %s\n' "$?" >&2
fi
```

## Safety discipline

- Elevate one command rather than an entire shell when practical.
- Read a script before elevating it; UAC confirms identity, not safety.
- Use `-WhatIf` with PowerShell commands that support it.
- Do not run editors, browsers, package managers, or downloaded scripts as
  administrator unless the operation actually requires it.
- Type `exit` to leave an elevated shell.
- Use `gsudo status` when unsure whether the console or cache is elevated.

Official reference: <https://github.com/gerardog/gsudo>
