# Curated command-line tools

The bootstrap scripts install a useful baseline without requiring a framework
such as Oh My Zsh. Every tool is optional; learn the built-ins first and adopt
these when they solve a real annoyance.

| Tool | Replaces or improves | First command to learn |
|---|---|---|
| `git` | version control | `git status` |
| `rg` (ripgrep) | recursive text search | `rg 'pattern'` |
| `fd` | friendly file search | `fd '\.json$'` |
| `fzf` | fuzzy selection | `Ctrl-r` after shell integration |
| `bat` | syntax-highlighted file viewing | `bat README.md` |
| `jq` | JSON querying | `jq '.items[]' file.json` |
| `eza` | modern directory listing | `eza -lah --git` |
| `zoxide` | frecency-based directory jumps | `z project-name` |
| `tmux` | persistent terminal workspaces | `tmux new -s dev` |
| `shellcheck` | catches shell script mistakes | `shellcheck file.sh` |
| `gh` | GitHub from the terminal | `gh status` |
| `starship` | cross-shell prompt | `starship explain` |

## Install the baseline

```bash
./bash/bootstrap.sh --dry-run
./bash/bootstrap.sh
```

The Unix installer supports Apt (Ubuntu/WSL), DNF (Fedora), and Homebrew
(macOS/Linux). Package availability varies slightly by distribution, so the
script installs the reliable core; its final message lists optional modern
tools that may use a distribution-specific package source.

```powershell
.\ps\bootstrap.ps1 -WhatIf
.\ps\bootstrap.ps1
```

Add `-IncludeDesktopApps` on Windows to include VS Code, Windows Terminal,
Chrome, and Docker Desktop. Winget installation is per package, so one failure
does not prevent the remaining packages from being attempted.

## Suggested adoption order

1. Start with Git, `rg`, `jq`, tmux, and the shell's native history search.
2. Add `fzf` after you are comfortable with history and pipes.
3. Add `zoxide` after ordinary `cd` navigation is muscle memory.
4. Try `bat`, `fd`, and `eza`, while remembering their portable equivalents.
5. Enable Starship last; a prompt should report useful context without slowing
   every command.

Keep optional initialization in `~/.config/scripts/local.sh` or `local.ps1`.
The example local files contain commented snippets for zoxide and Starship.
