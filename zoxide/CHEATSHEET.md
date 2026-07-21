# zoxide cheat sheet

zoxide is an optional smarter `cd`. It learns directories you visit and adds
the shell functions `z` and, when supported, `zi`. The executable remains
`zoxide`; the short functions are part of zoxide’s official shell integration,
not aliases invented by this repository.

## Install and initialize

The bootstrap scripts install zoxide. Enable its official integration in your
machine-local profile only after installation.

```bash
# ~/.config/scripts/local.sh (Bash)
eval "$(zoxide init bash)"
```

```zsh
# ~/.config/scripts/local.sh (Zsh)
eval "$(zoxide init zsh)"
```

Because one local file can be sourced by either shell, this portable form is
usually better:

```bash
if command -v zoxide >/dev/null 2>&1; then
  if [[ -n ${ZSH_VERSION:-} ]]; then
    eval "$(zoxide init zsh)"
  else
    eval "$(zoxide init bash)"
  fi
fi
```

```powershell
# ~/.config/scripts/local.ps1
if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    Invoke-Expression (& { (zoxide init powershell | Out-String) })
}
```

Restart the shell and inspect what was added with `type z` or `Get-Command z`.

## Daily use

```text
z project             jump to the best-ranked matching directory
z project api         match multiple search terms
z -                   return to the previous directory
zi project            choose interactively (requires a selector such as fzf)
```

Use the native executable to inspect and manage its database:

```bash
zoxide query project
zoxide query --list
zoxide query --score project
zoxide add /path/to/project
zoxide remove /path/to/project
zoxide import --from autojump ~/.local/share/autojump/autojump.txt
zoxide --help
```

Do not alias `cd` to `z` while learning; keeping both makes the standard shell
command transferable. Official setup and configuration:
<https://github.com/ajeetdsouza/zoxide>.
