# Zsh setup: standard first

Zsh is a shell, while Oh My Zsh, Powerlevel10k, and plugins are optional layers.
Start with stock Zsh so its completion, history, globbing, and startup files are
visible rather than hidden behind a framework.

## Install and select it

```bash
sudo apt-get update && sudo apt-get install zsh   # Debian/Ubuntu/WSL
sudo dnf install zsh                              # Fedora/RHEL family
brew install zsh                                  # Homebrew, if a newer one is needed
zsh --version
command -v zsh
chsh -s "$(command -v zsh)"                       # change login shell; log out/in
```

On WSL, `chsh` affects the Linux user. Confirm with `getent passwd "$USER"` and
`printf '%s\n' "$SHELL"` after starting a new login session.

## Know the startup files

| File | Read when | Good contents |
|---|---|---|
| `~/.zshenv` | every Zsh, including scripts | almost nothing; small universal exports only |
| `~/.zprofile` | login shell | login/session environment |
| `~/.zshrc` | interactive shell | completion, history, prompt, interactive integrations |
| `~/.zlogin` | login shell, after `.zshrc` | rare post-login commands |
| `~/.zlogout` | login shell exits | rare cleanup |

This repository adds one marked source line to `.zshrc`; it never replaces the
file. Preview it with `./install.sh --zsh --dry-run`, then install with
`./install.sh --zsh`.

## Minimal native configuration

Put machine-only settings in `~/.config/scripts/local.sh`, which the shared
profile loads last:

```zsh
# Native Zsh completion
autoload -Uz compinit
compinit

# Native history
HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt APPEND_HISTORY HIST_IGNORE_DUPS

# Use a simple native prompt while learning
PROMPT='%n@%m:%~%# '
```

Useful native commands:

```zsh
bindkey                         # show key bindings
setopt                          # enabled shell options
unsetopt                        # disabled options
autoload -Uz compinit && compinit
whence -va git                  # all command resolutions
functions z                     # inspect a function
zsh -f                          # start without user startup files
zsh -n ~/.zshrc                 # parse without executing
```

## Add-ons without lock-in

Add one integration at a time and document it. `zoxide init zsh`,
`starship init zsh`, and completion scripts generate shell code, so inspect with
the command without `eval` before enabling it. A framework or theme should be
optional—not required for basic navigation, Git, or tmux.

Run `doctor.sh` after installation. It reports common portability layers and
duplicate PATH entries without altering the profile. Zsh documentation:
<https://zsh.sourceforge.io/Doc/>.
