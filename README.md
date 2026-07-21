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

Preview an installation without changing anything:

```bash
./install.sh --dry-run
```

```powershell
.\install.ps1 -WhatIf
```

## What you get

```text
scripts/
├── install.ps1              # install/update the PowerShell profile loader
├── install.sh               # install/update Bash, Zsh, and tmux loaders
├── CHEATSHEET.md            # cross-shell command map
├── ps/
│   ├── profile.ps1          # portable PowerShell functions and aliases
│   ├── bootstrap.ps1        # install a curated Windows CLI toolset
│   ├── local.example.ps1    # template for private machine settings
│   ├── COMMANDS.md          # PowerShell learning reference
│   └── devsetup.ps1         # example multi-app development launcher
├── bash/
│   ├── profile.sh           # shared Bash/Zsh functions and aliases
│   ├── bootstrap.sh         # install a curated Unix/WSL CLI toolset
│   ├── local.example.sh     # template for private machine settings
│   ├── COMMANDS.md          # Bash/Zsh learning reference
│   └── devsetup.sh          # example multi-app development launcher
├── tmux/
│   ├── tmux.conf            # practical, plugin-free tmux defaults
│   └── COMMANDS.md          # tmux key reference
└── tools/check.sh            # syntax checks for the repository
```

## Everyday workflow

These names intentionally work similarly in each shell:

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

There are also a few transparent Git shortcuts: `gs` (status), `ga` (add),
`gcm` (commit), `gd` (diff), `glg` (compact log), and `gco` (switch).
Learn the full commands too; the shortcuts should save typing, not hide Git.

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

Use that file for project paths, work-only aliases, secrets-free environment
variables, and overrides. Never put tokens or passwords in either this repo or
your shell profile; use the operating system credential store or a password
manager instead.

## tmux

`install.sh` enables the included config when tmux is installed. Start with:

```bash
tmux new -s dev
```

The prefix is `Ctrl-a`. The most useful keys are `Ctrl-a |` (split right),
`Ctrl-a -` (split down), `Ctrl-a h/j/k/l` (move), `Ctrl-a r` (reload), and
`Ctrl-a d` (detach). See [tmux/COMMANDS.md](tmux/COMMANDS.md) for the rest.

## Make it yours

- Keep `profile.ps1` and `profile.sh` fast: aliases and small functions only.
- Put repeatable, multi-step work in a named script with help and safe defaults.
- Prefer explicit parameters over hard-coded drive letters or project names.
- Run `./tools/check.sh` before committing profile changes.
- Add one shortcut only after you have typed the long command enough to
  understand it.

The existing Windows cleanup and Winget scripts remain standalone utilities.
Review destructive maintenance scripts before running them, especially on a
new machine.

For a fresh machine, review and run `bash/bootstrap.sh` or `ps/bootstrap.ps1`
to install the curated command-line tools described in [TOOLS.md](TOOLS.md).
