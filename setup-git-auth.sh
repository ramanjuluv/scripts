#!/usr/bin/env bash
set -euo pipefail

usage() {
  printf 'Usage: %s [--rollback]\n' "${0##*/}"
}

rollback=0
case "${1:-}" in
  --rollback) rollback=1 ;;
  "" ) ;;
  -h|--help) usage; exit 0 ;;
  * ) usage >&2; exit 2 ;;
esac

require_command() {
  if ! command -v "$1" >/dev/null 2>&1; then
    printf 'Required command not found: %s\n' "$1" >&2
    exit 1
  fi
}

require_command git

repo_root=$(git rev-parse --show-toplevel 2>/dev/null) || {
  printf 'Run this from inside the scripts repository.\n' >&2
  exit 1
}

repo_name=${repo_root##*/}
if [[ $repo_name != scripts ]]; then
  printf 'Refusing to run outside a repository named scripts: %s\n' "$repo_root" >&2
  exit 1
fi

cd "$repo_root"

remote_url=$(git remote get-url origin 2>/dev/null) || {
  printf 'This repository has no origin remote.\n' >&2
  exit 1
}

case "$remote_url" in
  https://github.com/*|http://github.com/*) ;;
  *) printf 'Refusing to configure non-GitHub HTTPS remote: %s\n' "$remote_url" >&2; exit 1 ;;
esac

if (( rollback )); then
  git config --local --unset-all credential.https://github.com.helper 2>/dev/null || true
  printf 'Removed repository-local GitHub credential helper override.\n'
  exit 0
fi

require_command gh
if ! gh auth status >/dev/null 2>&1; then
  printf 'GitHub CLI is not authenticated. Run: gh auth login\n' >&2
  exit 1
fi

git config --local --unset-all credential.https://github.com.helper 2>/dev/null || true
git config --local --add credential.https://github.com.helper ""
git config --local --add credential.https://github.com.helper "!gh auth git-credential"

printf 'Repository-local credential helper configuration:\n'
git config --local --show-origin --get-all credential.https://github.com.helper
