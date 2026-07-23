# Shellcraft

A portable, learn-as-you-use-it developer shell kit for PowerShell, Bash, Zsh,
WSL, and tmux. Clone it anywhere, run one installer, and keep machine-specific
paths in a local file that is not committed.

## Five-minute setup

### Windows / PowerShell

```powershell
git clone <your-repo-url> D:\scripts
Set-Location D:\scripts
.\install.ps1
```

Restart PowerShell, then run `devhelp`.

The installer also sets user `SCRIPTS_HOME` and appends only `D:\scripts\ps`
and `D:\scripts\tools` (or the equivalent clone location) to the user PATH.
Preview all changes with `-WhatIf`, or use `-SkipEnvironment` to install only
the profile loader.

### WSL, Linux, or macOS

```bash
git clone <your-repo-url> ~/scripts
cd ~/scripts
./install.sh
exec "$SHELL" -l
```

Run `devhelp` for the commands added by this toolkit and `tmuxhelp` for the
tmux keys. The installers only add a small, clearly marked source block to
your existing profiles. They are safe to run again and create a timestamped
backup before changing a file.

Everything outside the marked block is preserved in place. Existing SSH,
Lightsail, credential, framework, prompt, and other machine-specific settings
are not copied into this repository or reordered. Remember that a profile
backup also contains whatever secrets were already in that profile; protect it
with the same care and migrate long-lived credentials to a credential store.

Preview an installation without changing anything:

```bash
./install.sh --dry-run
```

```powershell
.\install.ps1 -WhatIf
```

After either setup, run the read-only audit:

```bash
doctor.sh
```

```powershell
doctor.ps1
```

## What you get

```text
scripts/
├── install.ps1              # install/update the PowerShell profile loader
├── install.sh               # install/update Bash, Zsh, and tmux loaders
├── setup-git-auth.ps1       # repo-local GitHub HTTPS auth repair
├── setup-git-auth.sh        # repo-local GitHub HTTPS auth repair
├── CHEATSHEET.md            # cross-shell command map
├── ENVIRONMENT.md           # variables, PATH, Windows/WSL translation
├── CUSTOMIZATIONS.md        # every non-stock behavior in one place
├── SHORTCUTS.md             # optional abbreviations and full expansions
├── docs/
│   └── git-authentication.md # local HTTPS auth notes and rollback
├── git/CHEATSHEET.md        # standard Git workflow and recovery
├── gsudo/CHEATSHEET.md      # Windows elevation and UAC cache safety
├── ollama/CHEATSHEET.md     # local models, server, API, and resources
├── grep/CHEATSHEET.md       # portable grep plus fast ripgrep searches
├── zoxide/CHEATSHEET.md     # optional official z/zi shell integration
├── zsh/SETUP.md             # stock-first Zsh installation and startup files
├── docker/CHEATSHEET.md     # Docker Desktop, containers, Compose, cleanup
├── ssh/CHEATSHEET.md        # OpenSSH connections, keys, config, forwarding
├── curl/CHEATSHEET.md       # HTTP transfer and diagnostics
├── jq/CHEATSHEET.md         # structural JSON queries and transformations
├── windows/POWERTOYS.md     # optional PowerToys modules and installation
├── ps/
│   ├── profile.ps1          # portable, documented PowerShell helpers
│   ├── shortcuts.ps1        # opt-in, expansion-printing shortcuts
│   ├── bootstrap.ps1        # install a curated Windows CLI toolset
│   ├── local.example.ps1    # template for private machine settings
│   ├── COMMANDS.md          # PowerShell learning reference
│   ├── SETUP.md             # PowerShell 7, profiles, help, modules, PSReadLine
│   ├── MAINTENANCE.md       # safe cleanup and memory guide
│   ├── memory-report.ps1    # read-only RAM diagnosis by default
│   ├── legacy-clean-c-drive.ps1 # guarded original aggressive cleanup
│   └── devsetup.ps1         # example multi-app development launcher
├── bash/
│   ├── profile.sh           # shared, documented Bash/Zsh helpers
│   ├── shortcuts.sh         # opt-in, expansion-printing shortcuts
│   ├── bootstrap.sh         # install a curated Unix/WSL CLI toolset
│   ├── local.example.sh     # template for private machine settings
│   ├── COMMANDS.md          # Bash/Zsh learning reference
│   └── devsetup.sh          # example multi-app development launcher
├── tmux/
│   ├── tmux.conf            # stock keys plus three documented settings
│   └── COMMANDS.md          # tmux key reference
└── tools/
    ├── check.sh              # repository syntax and behavior checks
    ├── check.ps1             # PowerShell parser/profile/cleanup test runner
    ├── doctor.sh             # read-only Unix/WSL portability audit
    ├── doctor.ps1            # read-only Windows portability audit
    └── test-cleanup.ps1      # isolated cleanup safety behavior tests
```

## Learning map

Start with the platform and shell, then add tools one at a time:

1. [ENVIRONMENT.md](ENVIRONMENT.md) — variables, `PATH`, and command resolution.
2. [bash/COMMANDS.md](bash/COMMANDS.md) or [ps/COMMANDS.md](ps/COMMANDS.md) — native shell syntax.
3. [git/CHEATSHEET.md](git/CHEATSHEET.md) — the standard inspect/stage/commit workflow.
4. [docs/git-authentication.md](docs/git-authentication.md) — this repo's local HTTPS GitHub auth override.
5. [grep/CHEATSHEET.md](grep/CHEATSHEET.md) — portable search, regex, and ripgrep.
6. [tmux/COMMANDS.md](tmux/COMMANDS.md) — stock `Ctrl-b` keys and native tmux commands.
7. [zsh/SETUP.md](zsh/SETUP.md) and [zoxide/CHEATSHEET.md](zoxide/CHEATSHEET.md) — optional layers, explicitly initialized.
8. [docker/CHEATSHEET.md](docker/CHEATSHEET.md) — containers and Compose.
9. [gsudo/CHEATSHEET.md](gsudo/CHEATSHEET.md) — deliberate Windows elevation.
10. [ollama/CHEATSHEET.md](ollama/CHEATSHEET.md) — local model and server management.
11. [TOOLS.md](TOOLS.md) — SSH, curl, jq, PowerToys, and the wider tool catalog.

## Repository helpers

These names are repository customizations—not native shell or tool syntax. They
work similarly in each shell and every implementation is expanded in
[CUSTOMIZATIONS.md](CUSTOMIZATIONS.md):

```text
devhelp          show the toolkit command menu
ni notes.md      create a file (`ni` also makes parent folders in Bash/Zsh)
mkcd api         create a directory and enter it
croot            jump to this repository
edit .           open a path in VS Code, or $EDITOR as a fallback
edge [URL]       open Edge
chrome [URL]     open Chrome
openhere         open the current folder in Explorer/Finder/file manager
ports            show listening TCP ports
killport 3000    stop the process listening on port 3000
serve 8000       serve the current folder over HTTP
extract file.zip extract a common archive
reload           restart/reload the current shell profile
```

Opaque abbreviations are disabled by default. Use full commands such as
`git status`, `git add`, and `git commit` while learning. After they become
muscle memory, [SHORTCUTS.md](SHORTCUTS.md) describes an optional shortcut
layer that prints each full expansion before running it.

## Personal settings without merge conflicts

Copy the relevant example once:

```bash
mkdir -p ~/.config/scripts
cp bash/local.example.sh ~/.config/scripts/local.sh
```

```powershell
New-Item -ItemType Directory -Force ~/.config/scripts
Copy-Item ps/local.example.ps1 ~/.config/scripts/local.ps1
```

Use that file for project paths, secrets-free environment variables, and
deliberate overrides. Prefer full commands while learning.
Never put tokens or passwords in either this repo or your shell profile; use
the operating system credential store or a password manager instead.

## tmux

`install.sh` enables the included config when tmux is installed. Start with:

```bash
tmux new-session -s dev
```

The prefix and keys remain standard. Useful keys are `Ctrl-b %` (split
left/right), `Ctrl-b "` (split top/bottom), `Ctrl-b Arrow` (move), `Ctrl-b d`
(detach), and `Ctrl-b ?` (show bindings). See
[tmux/COMMANDS.md](tmux/COMMANDS.md) for the native command names behind them.

## Make it yours

- Keep `profile.ps1` and `profile.sh` fast: environment and small documented
  helpers only.
- Put repeatable, multi-step work in a named script with help and safe defaults.
- Prefer explicit parameters over hard-coded drive letters or project names.
- Run `./tools/check.sh` before committing profile changes.
- Add one shortcut only after you have typed the long command enough to
  understand it.
- Check [CUSTOMIZATIONS.md](CUSTOMIZATIONS.md) for every behavior the profiles
  and tmux config change.

## Verification and maintenance

Run the cross-platform entry point from WSL/Linux/macOS:

```bash
./tools/check.sh
```

It checks Bash and Zsh syntax, installer idempotency and permissions, shortcut
defaults, relative Markdown links, stock tmux bindings, PowerShell parsing and
profile behavior when PowerShell is available, and isolated cleanup tests.

Run the PowerShell checks directly when needed:

```powershell
.\tools\check.ps1
.\tools\test-cleanup.ps1
```

`check.ps1` creates only temporary test profiles and cleanup fixtures, removes
them afterward, and does not execute real cleanup targets. Use `doctor.sh` or
`doctor.ps1` for a read-only audit of the actual machine.

Windows cleanup is preview-first. `ps/clean-c-drive.ps1` reports age-qualified
cache files and does nothing until `-Apply` is supplied; every broader category
has a separate opt-in switch. RAM diagnosis is handled by the read-only
`ps/memory-report.ps1`. Read [ps/MAINTENANCE.md](ps/MAINTENANCE.md) before using
either workflow. Winget upgrades are likewise list-only until `-Apply`.
The main cleaner supports a safe aggregate `-All`; the original aggressive
directory sweep is preserved separately with additional data-loss guards.

For a fresh machine, review and run `bash/bootstrap.sh` or `ps/bootstrap.ps1`
to install the curated command-line tools described in [TOOLS.md](TOOLS.md).

## Fresh-machine sequence

Keep package installation, profile integration, and personal configuration as
separate, inspectable stages:

1. Clone the repo and read this page plus [CUSTOMIZATIONS.md](CUSTOMIZATIONS.md).
2. Preview `bash/bootstrap.sh --dry-run` or `ps/bootstrap.ps1 -WhatIf`, then run
   it. On Windows, `-Interactive` asks about each optional group. Desktop
   essentials, Chrome, Docker Desktop, and Ollama otherwise require explicit
   switches. Docker Desktop is never implied by `-IncludeDesktopApps`, asks for
   final confirmation, and is skipped when Docker is detected inside WSL unless
   a separate dual-engine override is supplied.
3. Preview and run the platform installer (`install.sh` or `install.ps1`).
4. Put machine-only, secrets-free changes in `~/.config/scripts/local.*`.
5. Run `doctor.sh` / `doctor.ps1`, then `tools/check.sh`.
6. Verify commands with `type -a NAME` or `Get-Command NAME -All`.

The repo provides a repeatable baseline, not a frozen machine image. Language
runtimes and project-specific SDKs should follow each project's version manager
or setup instructions.
