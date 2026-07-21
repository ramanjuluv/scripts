# Optional learning shortcuts

Short abbreviations are disabled by default. That is deliberate: your shell
history should contain the commands you are learning, and repetition should
build transferable muscle memory.

Commands such as `mkcd`, `killport`, and `openhere` remain enabled because they
name a higher-level action or safely combine several operations. They are not
abbreviations for a single command.

## Always-available workflow functions

| Command | What it is built from |
|---|---|
| `ni FILE` | Bash/Zsh: `mkdir -p` for a missing parent, then `touch`; PowerShell: built-in alias for `New-Item` |
| `touch FILE` | PowerShell implementation of Unix `touch` behavior |
| `mkcd DIR` | `mkdir` / `New-Item`, followed by `cd` / `Set-Location` |
| `croot` | `cd` / `Set-Location` to this repository |
| `edit PATH` | VS Code's `code`, falling back to `$EDITOR` |
| `edge`, `chrome` | Platform-aware application launchers |
| `openhere` | Explorer, Finder, or the Linux default file manager |
| `ports` | `ss`/`lsof` or `Get-NetTCPConnection` |
| `killport PORT` | Resolves the listening PID, then uses `kill` / `Stop-Process` |
| `serve PORT` | `python -m http.server` |
| `extract ARCHIVE` | `tar`, `unzip`, `7z`, or `Expand-Archive` based on format |
| `reload` | Restarts the login shell or reloads the PowerShell profile |
| `tmuxhelp`, `shortcuthelp` | Opens the corresponding tracked reference |

On Debian/Ubuntu the packages may install `batcat` and `fdfind`. The profile
does not alias those names; use the installed executable name or create a
deliberate machine-local alias after you understand the distinction.

## Optional abbreviations

| Shortcut | Full expansion | Why it exists |
|---|---|---|
| `ll` | `ls -lah` / `Get-ChildItem` | Detailed listing |
| `la` | `ls -A` / `Get-ChildItem -Force` | Include hidden items |
| `gs` | `git status --short --branch` | Compact repository state |
| `ga PATH` | `git add PATH` | Stage selected paths |
| `gcm` | `git commit` | Create a commit |
| `gd` | `git diff` | Inspect unstaged changes |
| `glg` | `git log --graph --decorate --oneline --all -20` | Compact history graph |
| `gco BRANCH` | `git switch BRANCH` | Change branches |
| `..`, `...`, `....` | `cd ..`, `cd ../..`, `cd ../../..` | Bash/Zsh navigation only |
| `cls` | `clear` | Bash/Zsh screen clearing only |

Except for the navigation aliases, these helpers print the full command before
running it. This makes the expansion visible but does not change what is stored
in shell history, so full commands are still better during active learning.

## Enable them

Add this to `~/.config/scripts/local.sh`:

```bash
export SHELLCRAFT_ENABLE_SHORTCUTS=1
```

Or add this to `~/.config/scripts/local.ps1`:

```powershell
$env:SHELLCRAFT_ENABLE_SHORTCUTS = '1'
```

Restart the shell and run `shortcuthelp`. Disable them by deleting or
commenting out that line.

## Recommended learning discipline

1. Type the full command until you can explain every option.
2. Use shell history (`Ctrl-r`) before creating an abbreviation.
3. Enable a shortcut only for commands you already know.
4. Periodically type the full form to keep it available from memory.
5. In scripts and documentation, always use clear full command names.

PowerShell itself ships with aliases such as `ni`, `ls`, `cat`, and `rm`.
Use `Get-Alias ni` to reveal an alias and prefer the full cmdlet name in `.ps1`
files—for example, `New-Item`, `Get-ChildItem`, `Get-Content`, and `Remove-Item`.
