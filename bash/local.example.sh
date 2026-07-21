# Copy to ~/.config/scripts/local.sh and customize it.
# shellcheck shell=bash
# This file is sourced after the shared profile and is not tracked from there.

# Your main projects folder.
export PROJECTS_HOME="$HOME/projects"

# Pick your editor. VS Code is already preferred by the `edit` function.
export EDITOR=vim

# Short abbreviations are off by default. If you enable them, each Git/listing
# shortcut prints its full expansion before running. See SHORTCUTS.md.
# export SHELLCRAFT_ENABLE_SHORTCUTS=1

# Prefer the standard command while learning:
# cd "$PROJECTS_HOME"

# Add personal tools without hard-coding them into the shared profile.
# export PATH="$HOME/.local/bin:$PATH"
# See ENVIRONMENT.md before adding persistent PATH entries.

# Optional modern prompt/navigation tools (installed by bootstrap.sh where
# available). Enable only the ones you enjoy.
# command -v starship >/dev/null 2>&1 && eval "$(starship init "$(basename "$SHELL")")"
# command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init "$(basename "$SHELL")")"
