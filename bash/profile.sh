# Shared interactive profile for Bash and Zsh.
# This file is sourced by ~/.bashrc and/or ~/.zshrc; do not execute it directly.
# shellcheck shell=bash

if [[ ${SHELLCRAFT_PROFILE_LOADED:-} == "$$" ]]; then
  return 0
fi
typeset +x SHELLCRAFT_PROFILE_LOADED 2>/dev/null || true
SHELLCRAFT_PROFILE_LOADED=$$

if [[ -n ${BASH_VERSION:-} ]]; then
  _shellcraft_profile_file=${BASH_SOURCE[0]}
elif [[ -n ${ZSH_VERSION:-} ]]; then
  # shellcheck disable=SC2296 # This branch intentionally uses Zsh's %N expansion.
  _shellcraft_profile_file=${(%):-%N}
else
  _shellcraft_profile_file=$0
fi

export SCRIPTS_HOME
SCRIPTS_HOME=$(cd -- "$(dirname -- "$_shellcraft_profile_file")/.." && pwd -P)
unset _shellcraft_profile_file

# Make this repository's descriptively named scripts available without hiding
# native commands. The case check keeps repeated profile loads idempotent.
_sc_path_prepend() {
  case ":$PATH:" in
    *":$1:"*) ;;
    *) PATH="$1:$PATH" ;;
  esac
}
_sc_path_prepend "$SCRIPTS_HOME/tools"
_sc_path_prepend "$SCRIPTS_HOME/bash"
export PATH
unset -f _sc_path_prepend

# Colors are enabled only when output is a terminal.
if [[ -t 1 ]]; then
  _sc_blue='\033[34m'
  _sc_green='\033[32m'
  _sc_yellow='\033[33m'
  _sc_reset='\033[0m'
else
  _sc_blue=''
  _sc_green=''
  _sc_yellow=''
  _sc_reset=''
fi

ni() {
  if (($# == 0)); then
    printf 'Usage: ni FILE...\n' >&2
    return 2
  fi

  local file parent
  for file in "$@"; do
    parent=$(dirname -- "$file")
    [[ $parent == . ]] || mkdir -p -- "$parent"
    touch -- "$file"
  done
}

mkcd() {
  if (($# != 1)); then
    printf 'Usage: mkcd DIRECTORY\n' >&2
    return 2
  fi
  mkdir -p -- "$1" || return
  cd -- "$1" || return
}

croot() {
  cd -- "$SCRIPTS_HOME" || return
}

edit() {
  local target=${1:-.}
  if command -v code >/dev/null 2>&1; then
    code "$target"
  elif [[ -n ${EDITOR:-} ]]; then
    "$EDITOR" "$target"
  else
    # shellcheck disable=SC2016 # $EDITOR is instructional text, not expansion.
    printf 'Install VS Code CLI or set $EDITOR.\n' >&2
    return 127
  fi
}

_sc_windows_start() {
  if command -v cmd.exe >/dev/null 2>&1; then
    cmd.exe /c start "" "$@" >/dev/null 2>&1
  else
    return 127
  fi
}

edge() {
  if command -v microsoft-edge >/dev/null 2>&1; then
    microsoft-edge "$@" >/dev/null 2>&1 &
  elif command -v microsoft-edge-stable >/dev/null 2>&1; then
    microsoft-edge-stable "$@" >/dev/null 2>&1 &
  elif _sc_windows_start msedge "$@"; then
    :
  else
    printf 'Microsoft Edge was not found.\n' >&2
    return 127
  fi
}

chrome() {
  if command -v google-chrome >/dev/null 2>&1; then
    google-chrome "$@" >/dev/null 2>&1 &
  elif command -v google-chrome-stable >/dev/null 2>&1; then
    google-chrome-stable "$@" >/dev/null 2>&1 &
  elif _sc_windows_start chrome "$@"; then
    :
  else
    printf 'Google Chrome was not found.\n' >&2
    return 127
  fi
}

openhere() {
  local target=${1:-.}
  if command -v explorer.exe >/dev/null 2>&1; then
    if command -v wslpath >/dev/null 2>&1; then
      target=$(wslpath -w "$target")
    fi
    explorer.exe "$target" >/dev/null 2>&1
  elif command -v open >/dev/null 2>&1; then
    open "$target"
  elif command -v xdg-open >/dev/null 2>&1; then
    xdg-open "$target" >/dev/null 2>&1 &
  else
    printf 'No supported file manager opener was found.\n' >&2
    return 127
  fi
}

ports() {
  if command -v ss >/dev/null 2>&1; then
    ss -lntp
  elif command -v lsof >/dev/null 2>&1; then
    lsof -nP -iTCP -sTCP:LISTEN
  else
    netstat -an 2>/dev/null | grep LISTEN
  fi
}

killport() {
  if (($# != 1)) || [[ ! $1 =~ ^[0-9]+$ ]]; then
    printf 'Usage: killport PORT\n' >&2
    return 2
  fi

  local pids
  if command -v lsof >/dev/null 2>&1; then
    pids=$(lsof -tiTCP:"$1" -sTCP:LISTEN 2>/dev/null)
  elif command -v fuser >/dev/null 2>&1; then
    pids=$(fuser "$1/tcp" 2>/dev/null)
  else
    printf 'killport needs lsof or fuser.\n' >&2
    return 127
  fi

  if [[ -z $pids ]]; then
    printf 'Nothing is listening on port %s.\n' "$1"
    return 0
  fi

  printf 'Stopping PID(s) %s on port %s...\n' "$pids" "$1"
  # shellcheck disable=SC2086 # One or more numeric PIDs are intentionally split.
  kill $pids
}

serve() {
  local port=${1:-8000}
  if [[ ! $port =~ ^[0-9]+$ ]]; then
    printf 'Usage: serve [PORT]\n' >&2
    return 2
  fi
  if command -v python3 >/dev/null 2>&1; then
    python3 -m http.server "$port"
  elif command -v python >/dev/null 2>&1; then
    python -m http.server "$port"
  else
    printf 'Python is required for serve.\n' >&2
    return 127
  fi
}

extract() {
  if (($# != 1)) || [[ ! -f $1 ]]; then
    printf 'Usage: extract ARCHIVE\n' >&2
    return 2
  fi

  case "$1" in
    *.tar.bz2|*.tbz2) tar xjf "$1" ;;
    *.tar.gz|*.tgz) tar xzf "$1" ;;
    *.tar.xz|*.txz) tar xJf "$1" ;;
    *.tar) tar xf "$1" ;;
    *.bz2) bunzip2 "$1" ;;
    *.gz) gunzip "$1" ;;
    *.zip) unzip "$1" ;;
    *.7z) 7z x "$1" ;;
    *) printf 'Unsupported archive: %s\n' "$1" >&2; return 2 ;;
  esac
}

reload() {
  exec "${SHELL:-/bin/sh}" -l
}

tmuxhelp() {
  if command -v less >/dev/null 2>&1; then
    less "$SCRIPTS_HOME/tmux/COMMANDS.md"
  else
    cat "$SCRIPTS_HOME/tmux/COMMANDS.md"
  fi
}

shortcuthelp() {
  if command -v less >/dev/null 2>&1; then
    less "$SCRIPTS_HOME/SHORTCUTS.md"
  else
    cat "$SCRIPTS_HOME/SHORTCUTS.md"
  fi
}

devhelp() {
  printf '%bShellcraft helpers (nonstandard; see CUSTOMIZATIONS.md)%b\n' "$_sc_blue" "$_sc_reset"
  # shellcheck disable=SC2016 # $EDITOR below is instructional text.
  printf '  %-20s %s\n' \
    'ni FILE...' 'create files and missing parent directories' \
    'mkcd DIR' 'create a directory and enter it' \
    'croot' 'jump to this scripts repository' \
    'edit [PATH]' 'open VS Code or $EDITOR' \
    'edge/chrome [URL]' 'open a browser (including from WSL)' \
    'openhere [PATH]' 'open the graphical file manager' \
    'ports' 'show listening TCP ports' \
    'killport PORT' 'stop the listener on a port' \
    'serve [PORT]' 'serve this directory; default port 8000' \
    'extract ARCHIVE' 'extract a common archive format' \
    'reload' 'restart the login shell' \
    'tmuxhelp' 'open the tmux key reference' \
    'shortcuthelp' 'explain optional shortcuts and expansions'
  if [[ ${SHELLCRAFT_ENABLE_SHORTCUTS:-0} == 1 ]]; then
    printf '\n%bLearning shortcuts enabled.%b Each command prints its expansion first.\n' \
      "$_sc_yellow" "$_sc_reset"
  else
    printf '\n%bLearning shortcuts disabled.%b Use full commands while building muscle memory.\n' \
      "$_sc_green" "$_sc_reset"
  fi
  printf 'Full references: %s/{CHEATSHEET.md,bash/COMMANDS.md}\n' "$SCRIPTS_HOME"
  printf 'Customization inventory: %s/CUSTOMIZATIONS.md\n' "$SCRIPTS_HOME"
}

# Load private, machine-specific customizations last so they can override us.
_sc_local_profile=${XDG_CONFIG_HOME:-$HOME/.config}/scripts/local.sh
if [[ -r $_sc_local_profile ]]; then
  # shellcheck source=/dev/null
  source "$_sc_local_profile"
fi
unset _sc_local_profile

if [[ ${SHELLCRAFT_ENABLE_SHORTCUTS:-0} == 1 ]]; then
  # shellcheck disable=SC1091 # Resolved from the runtime repository location.
  source "$SCRIPTS_HOME/bash/shortcuts.sh"
fi
