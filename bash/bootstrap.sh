#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: bootstrap.sh [--dry-run]

Install a reliable CLI baseline using apt, dnf, or Homebrew. The script may
prompt for sudo on Linux. Review TOOLS.md before running it.
EOF
}

dry_run=false
while (($#)); do
  case "$1" in
    --dry-run) dry_run=true ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'Unknown option: %s\n' "$1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

run() {
  if $dry_run; then
    printf 'Would run:'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

if command -v apt-get >/dev/null 2>&1; then
  packages=(ca-certificates git curl openssh-client zsh grep findutils make gcc g++ unzip zip tmux ripgrep fd-find fzf bat jq shellcheck tree zoxide)
  run sudo apt-get update
  run sudo apt-get install -y "${packages[@]}"
elif command -v dnf >/dev/null 2>&1; then
  packages=(ca-certificates git curl openssh-clients zsh grep findutils make gcc gcc-c++ unzip zip tmux ripgrep fd-find fzf bat jq ShellCheck tree zoxide)
  run sudo dnf install -y "${packages[@]}"
elif command -v brew >/dev/null 2>&1; then
  packages=(git curl tmux ripgrep fd fzf bat jq shellcheck tree eza zoxide starship gh)
  run brew install "${packages[@]}"
else
  printf 'Supported package manager not found (apt-get, dnf, or brew).\n' >&2
  exit 1
fi

printf '\nBaseline complete. Optional next tools: eza, starship, and gh.\n'
printf 'See TOOLS.md and enable only what you want in ~/.config/scripts/local.sh.\n'
