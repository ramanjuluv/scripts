#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

Install small source blocks for this repository.

Options:
  --all       Configure Bash, Zsh, and tmux (default)
  --bash      Configure only ~/.bashrc
  --zsh       Configure only ~/.zshrc
  --tmux      Configure only ~/.tmux.conf
  --dry-run   Show changes without writing files
  -h, --help  Show this help
EOF
}

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
want_bash=false
want_zsh=false
want_tmux=false
dry_run=false
selection_seen=false

while (($#)); do
  case "$1" in
    --all) want_bash=true; want_zsh=true; want_tmux=true; selection_seen=true ;;
    --bash) want_bash=true; selection_seen=true ;;
    --zsh) want_zsh=true; selection_seen=true ;;
    --tmux) want_tmux=true; selection_seen=true ;;
    --dry-run) dry_run=true ;;
    -h|--help) usage; exit 0 ;;
    *) printf 'Unknown option: %s\n\n' "$1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

if ! $selection_seen; then
  want_bash=true
  want_zsh=true
  want_tmux=true
fi

shell_profile=$(printf '%q' "$repo_root/bash/profile.sh")
tmux_profile=${repo_root//\\/\\\\}
tmux_profile=${tmux_profile//\"/\\\"}

install_block() {
  local target=$1
  local block=$2
  local label=$3
  local start='# >>> shellcraft scripts >>>'
  local end='# <<< shellcraft scripts <<<'
  local parent temp temp_dir timestamp

  parent=$(dirname -- "$target")
  if ! $dry_run; then
    mkdir -p -- "$parent"
  fi
  if [[ -d $parent ]]; then
    temp_dir=$parent
  else
    temp_dir=${TMPDIR:-/tmp}
  fi
  temp=$(mktemp "$temp_dir/.${target##*/}.shellcraft.XXXXXX")

  if [[ -f $target ]]; then
    # Preserve the existing file's ownership and mode. Redirection below
    # replaces content without changing that copied metadata.
    cp -p -- "$target" "$temp"
    awk -v start="$start" -v end="$end" '
      $0 == start { skipping = 1; next }
      $0 == end { skipping = 0; next }
      !skipping { print }
    ' "$target" > "$temp"
  fi

  while [[ -s $temp ]] && [[ $(tail -c 1 "$temp" | wc -l) -eq 0 ]]; do
    printf '\n' >> "$temp"
  done
  printf '%s\n%s\n%s\n' "$start" "$block" "$end" >> "$temp"

  if [[ -f $target ]] && cmp -s -- "$target" "$temp"; then
    rm -f -- "$temp"
    printf 'Already configured: %s\n' "$label"
    return
  fi

  if $dry_run; then
    rm -f -- "$temp"
    printf 'Would configure: %s (%s)\n' "$label" "$target"
    return
  fi

  if [[ -f $target ]]; then
    timestamp=$(date +%Y%m%d-%H%M%S)
    cp -p -- "$target" "$target.bak.$timestamp"
  fi
  mv -- "$temp" "$target"
  printf 'Configured: %s (%s)\n' "$label" "$target"
}

$want_bash && install_block "$HOME/.bashrc" "[[ -f $shell_profile ]] && source $shell_profile" 'Bash'
$want_zsh && install_block "$HOME/.zshrc" "[[ -f $shell_profile ]] && source $shell_profile" 'Zsh'
$want_tmux && install_block "$HOME/.tmux.conf" "source-file \"$tmux_profile/tmux/tmux.conf\"" 'tmux'

# shellcheck disable=SC2016 # Show the literal command for the user's shell.
printf '\nDone. Restart the shell, or run: exec "\$SHELL" -l\n'
printf 'Then try: devhelp\n'
