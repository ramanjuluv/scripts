# Shared interactive profile for Bash and Zsh.
# This file is sourced by ~/.bashrc and/or ~/.zshrc; do not execute it directly.

if [[ -n ${SHELLCRAFT_PROFILE_LOADED:-} ]]; then
  return 0
fi
export SHELLCRAFT_PROFILE_LOADED=1

if [[ -n ${BASH_VERSION:-} ]]; then
  _shellcraft_profile_file=${BASH_SOURCE[0]}
elif [[ -n ${ZSH_VERSION:-} ]]; then
  _shellcraft_profile_file=${(%):-%N}
else
  _shellcraft_profile_file=$0
fi

export SCRIPTS_HOME
SCRIPTS_HOME=$(cd -- "$(dirname -- "$_shellcraft_profile_file")/.." && pwd -P)
unset _shellcraft_profile_file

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

# Navigation and listings. These are deliberately few and predictable.
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ll='ls -lah'
alias la='ls -A'
alias cls='clear'

# Ubuntu/Debian use different executable names for these two packages.
command -v bat >/dev/null 2>&1 || ! command -v batcat >/dev/null 2>&1 || alias bat='batcat'
command -v fd >/dev/null 2>&1 || ! command -v fdfind >/dev/null 2>&1 || alias fd='fdfind'

# Git: short enough to help, obvious enough to remember.
alias g='git'
alias gs='git status --short --branch'
alias ga='git add'
alias gcm='git commit'
alias gd='git diff'
alias glg='git log --graph --decorate --oneline --all -20'
alias gco='git switch'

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
  mkdir -p -- "$1" && cd -- "$1"
}

croot() {
  cd -- "$SCRIPTS_HOME"
}

edit() {
  local target=${1:-.}
  if command -v code >/dev/null 2>&1; then
    code "$target"
  elif [[ -n ${EDITOR:-} ]]; then
    "$EDITOR" "$target"
  else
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

devhelp() {
  printf '%bShellcraft commands%b\n' "$_sc_blue" "$_sc_reset"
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
    'tmuxhelp' 'open the tmux key reference'
  printf '\n%bGit:%b gs ga gcm gd glg gco    %bNavigation:%b .. ... .... ll la\n' \
    "$_sc_green" "$_sc_reset" "$_sc_yellow" "$_sc_reset"
  printf 'Full references: %s/{CHEATSHEET.md,bash/COMMANDS.md}\n' "$SCRIPTS_HOME"
}

# Load private, machine-specific customizations last so they can override us.
_sc_local_profile=${XDG_CONFIG_HOME:-$HOME/.config}/scripts/local.sh
if [[ -r $_sc_local_profile ]]; then
  # shellcheck source=/dev/null
  source "$_sc_local_profile"
fi
unset _sc_local_profile
