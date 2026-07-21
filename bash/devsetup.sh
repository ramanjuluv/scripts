#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: devsetup.sh [PROJECT] [options]

Open a project in VS Code and optionally start Docker and a browser.

Options:
  --browser edge|chrome  Browser to open (default: edge)
  --url URL              URL to open (default: http://localhost:3000)
  --docker               Ensure Docker is running
  --no-browser           Do not open a browser
  --dry-run              Print actions without running them
  -h, --help             Show this help
EOF
}

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
# shellcheck source=profile.sh
# shellcheck disable=SC1091 # Resolved beside this script at runtime.
source "$script_dir/profile.sh"

project=$PWD
browser=edge
url=http://localhost:3000
start_docker=false
open_browser=true
dry_run=false
project_set=false

while (($#)); do
  case "$1" in
    --browser)
      (($# >= 2)) || { printf '%s\n' '--browser requires a value' >&2; exit 2; }
      browser=$2; shift ;;
    --url)
      (($# >= 2)) || { printf '%s\n' '--url requires a value' >&2; exit 2; }
      url=$2; shift ;;
    --docker) start_docker=true ;;
    --no-browser) open_browser=false ;;
    --dry-run) dry_run=true ;;
    -h|--help) usage; exit 0 ;;
    -*) printf 'Unknown option: %s\n' "$1" >&2; usage >&2; exit 2 ;;
    *)
      $project_set && { printf 'Only one project path is allowed.\n' >&2; exit 2; }
      project=$1; project_set=true ;;
  esac
  shift
done

[[ $browser == edge || $browser == chrome ]] || {
  printf 'Browser must be edge or chrome.\n' >&2
  exit 2
}
[[ -d $project ]] || { printf 'Project directory not found: %s\n' "$project" >&2; exit 1; }
project=$(cd -- "$project" && pwd -P)

run() {
  if $dry_run; then
    printf 'Would run:'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

ensure_docker() {
  if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
    printf 'Docker is already running.\n'
    return
  fi

  if command -v powershell.exe >/dev/null 2>&1; then
    # shellcheck disable=SC2016 # This is literal PowerShell passed to powershell.exe.
    run powershell.exe -NoProfile -Command \
      'Start-Process "$env:ProgramFiles\Docker\Docker\Docker Desktop.exe"'
  elif command -v systemctl >/dev/null 2>&1; then
    run sudo systemctl start docker
  elif command -v service >/dev/null 2>&1; then
    run sudo service docker start
  else
    printf 'Could not find a supported way to start Docker.\n' >&2
    return 1
  fi
}

$start_docker && ensure_docker
run code "$project"
$open_browser && run "$browser" "$url"

printf 'Development workspace opened: %s\n' "$project"
