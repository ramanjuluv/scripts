# Customization inventory

This is the authoritative list of behavior this repository changes. The design
rule is: preserve native tool syntax, document every exception, and keep short
abbreviations opt-in.

## Installed automatically by the setup scripts

| Area | Change | How to inspect or undo |
|---|---|---|
| Bash | A marked block in `~/.bashrc` sources `bash/profile.sh` | Remove the `shellcraft scripts` block |
| Zsh | A marked block in `~/.zshrc` sources `bash/profile.sh` | Remove the marked block |
| PowerShell | A marked block in the current user's all-hosts profile sources `ps/profile.ps1` | Remove the marked block from `$PROFILE.CurrentUserAllHosts` |
| tmux | A marked block in `~/.tmux.conf` sources `tmux/tmux.conf` | Remove the marked block and run `tmux source-file ~/.tmux.conf` |
| Windows user environment | `install.ps1` sets `SCRIPTS_HOME` and appends this repo's `ps` and `tools` directories to user PATH | Run `install.ps1 -SkipEnvironment` to skip; remove the two user PATH entries and variable to undo |

Installers back up an existing target before changing it and are idempotent.
They do not install packages, change Git configuration, or change the prompt.
Unix loaders are appended after existing profile content. The PowerShell
installer preserves content outside its marked block and does not touch other
host-specific profile files. Existing machine credentials therefore remain
available but never enter this repository.

## Environment

The profiles export `SCRIPTS_HOME` to the repository root. PowerShell also keeps
the same value in `$global:ScriptsHome` for profile functions. Bash/Zsh prepends
`$SCRIPTS_HOME/bash` and `$SCRIPTS_HOME/tools` to PATH. PowerShell prepends the
equivalent `ps` and `tools` directories to its session PATH; its installer also
persists those two entries at user scope. This exposes descriptive script names
without shadowing native tool names.

Bash/Zsh uses the
non-exported, process-scoped `SHELLCRAFT_PROFILE_LOADED` guard; PowerShell uses
`$global:ShellcraftProfileLoaded`. These prevent duplicate loading within one
shell without suppressing setup in child shells. [ENVIRONMENT.md](ENVIRONMENT.md)
shows inspection, native syntax, persistence, and removal.

Machine-specific files are sourced last when present:

```text
~/.config/scripts/local.sh
~/.config/scripts/local.ps1
```

Nothing in those local files is managed by the repository.

## Always-available shell helpers

These are repository functions, not standard shell commands. Their underlying
commands are documented so you can choose the native form:

| Helper | Native command or composition |
|---|---|
| `devhelp` | Prints this repository's command index |
| `ni FILE` | Bash/Zsh only: `mkdir -p "$(dirname FILE)"` then `touch FILE`; `ni` in PowerShell is its built-in `New-Item` alias |
| `touch FILE` | PowerShell only: `Get-Item` plus `LastWriteTime`, or `New-Item -ItemType File` |
| `mkcd DIR` | `mkdir -p DIR && cd DIR`; PowerShell: `New-Item -ItemType Directory` then `Set-Location` |
| `croot` | `cd "$SCRIPTS_HOME"`; PowerShell: `Set-Location $env:SCRIPTS_HOME` |
| `edit PATH` | `code PATH`, falling back to the configured editor |
| `edge`, `chrome` | Starts the named browser using the platform application launcher |
| `openhere` | `explorer.exe`, `open`, `xdg-open`, or PowerShell `Invoke-Item` |
| `which NAME` | PowerShell only: detailed `Get-Command NAME -All` output |
| `ports` | `ss -lntp` / `lsof`; PowerShell: `Get-NetTCPConnection -State Listen` |
| `killport PORT` | Finds a listening PID, then uses `kill` / `Stop-Process` |
| `serve PORT` | `python -m http.server PORT` |
| `extract FILE` | Selects `tar`, `unzip`, `7z`, or `Expand-Archive` by file type |
| `reload` | `exec "$SHELL" -l`; PowerShell re-sources its all-hosts profile |
| `tmuxhelp` | Displays `tmux/COMMANDS.md` |
| `shortcuthelp` | Displays `SHORTCUTS.md` |

Use the native form while learning. Helpers are most useful after you can
explain their implementation or when they deliberately combine several steps.

## Optional abbreviations

`gs`, `ga`, `gcm`, `gd`, `glg`, `gco`, `ll`, `la`, `cls`, `..`, `...`, and
`....` are disabled unless `SHELLCRAFT_ENABLE_SHORTCUTS=1` is set in the local
profile. The optional files use a same-shell loaded guard
(`SHELLCRAFT_SHORTCUTS_LOADED` or `$global:ShellcraftShortcutsLoaded`). See
[SHORTCUTS.md](SHORTCUTS.md) for every expansion.

## tmux

No tmux key is rebound. Stock `Ctrl-b` keys, zero-based window numbering,
Emacs copy mode, mouse-off behavior, splits, movement, resize keys, status
format, and colors remain unchanged.

Only these non-key settings differ from stock tmux:

```tmux
set-option -g history-limit 50000
set-option -g focus-events on
set-option -g set-clipboard on
```

Inspect the live state with `tmux show-options -g` and native bindings with
`tmux list-keys -T prefix`.

## Explicit scripts

Bootstrap, cleanup, Winget, memory-report, and development-launcher scripts do
nothing merely because a profile is loaded. They run only when called. Cleanup
and package-update workflows are preview-first; their individual help and
[ps/MAINTENANCE.md](ps/MAINTENANCE.md) describe mutations.

`tools/doctor.sh` and `tools/doctor.ps1` are read-only. They inspect command
availability, profile installation, PATH duplication, Git identity presence,
and obvious credential assignments. Credential values are always redacted.
