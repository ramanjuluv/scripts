# Copy to ~/.config/scripts/local.sh and customize it.
# This file is sourced after the shared profile and is not tracked from there.

# Your main projects folder.
export PROJECTS_HOME="$HOME/projects"

# Pick your editor. VS Code is already preferred by the `edit` function.
export EDITOR=vim

# Examples of genuinely personal shortcuts:
alias cprojects='cd "$PROJECTS_HOME"'
# alias cwork='cd /mnt/d/work'

# Add personal tools without hard-coding them into the shared profile.
# export PATH="$HOME/.local/bin:$PATH"

# Optional modern prompt/navigation tools (installed by bootstrap.sh where
# available). Enable only the ones you enjoy.
# command -v starship >/dev/null 2>&1 && eval "$(starship init "$(basename "$SHELL")")"
# command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init "$(basename "$SHELL")")"
