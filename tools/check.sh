#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
cd "$repo_root"

printf 'Checking Bash syntax...\n'
while IFS= read -r file; do
  bash -n "$file"
done < <(find . -type f -name '*.sh' -not -path './.git/*' -print)

printf 'Checking Unix installer idempotency and permission preservation...\n'
test_home=$(mktemp -d)
cleanup_install_test() { rm -rf -- "$test_home"; }
trap cleanup_install_test EXIT
printf '# existing Bash settings\n' > "$test_home/.bashrc"
printf '# existing Zsh settings\n' > "$test_home/.zshrc"
printf '# existing tmux settings\n' > "$test_home/.tmux.conf"
chmod 640 "$test_home/.bashrc" "$test_home/.zshrc" "$test_home/.tmux.conf"
HOME="$test_home" ./install.sh >/dev/null
HOME="$test_home" ./install.sh >/dev/null
for installed_file in "$test_home/.bashrc" "$test_home/.zshrc" "$test_home/.tmux.conf"; do
  [[ $(grep -cF '# >>> shellcraft scripts >>>' "$installed_file") -eq 1 ]]
  if stat -c '%a' "$installed_file" >/dev/null 2>&1; then
    [[ $(stat -c '%a' "$installed_file") == 640 ]]
  else
    [[ $(stat -f '%Lp' "$installed_file") == 640 ]]
  fi
done
cleanup_install_test
trap - EXIT

if command -v zsh >/dev/null 2>&1; then
  printf 'Checking shared profile with Zsh...\n'
  zsh -n bash/profile.sh
fi

printf 'Checking default learning profile behavior...\n'
SHELLCRAFT_ENABLE_SHORTCUTS=0 XDG_CONFIG_HOME="$repo_root/.missing-test-config" \
  bash -c 'source bash/profile.sh; ! type gs >/dev/null 2>&1; type mkcd shortcuthelp >/dev/null'
SHELLCRAFT_PROFILE_LOADED=1 XDG_CONFIG_HOME="$repo_root/.missing-test-config" \
  bash -c 'source bash/profile.sh; type mkcd >/dev/null; [[ $SHELLCRAFT_PROFILE_LOADED == $$ ]]'
if command -v zsh >/dev/null 2>&1; then
  SHELLCRAFT_ENABLE_SHORTCUTS=0 XDG_CONFIG_HOME="$repo_root/.missing-test-config" \
    zsh -c 'source bash/profile.sh; (( $+functions[gs] == 0 )); (( $+functions[mkcd] == 1 ))'
fi

if command -v shellcheck >/dev/null 2>&1; then
  printf 'Running ShellCheck...\n'
  mapfile -t shell_files < <(find . -type f -name '*.sh' -not -path './.git/*' -print)
  shellcheck "${shell_files[@]}"
else
  printf 'ShellCheck not installed; skipping lint.\n'
fi

printf 'Checking documentation links and expected learning guides...\n'
for guide in \
  grep/CHEATSHEET.md zoxide/CHEATSHEET.md zsh/SETUP.md docker/CHEATSHEET.md \
  windows/POWERTOYS.md ps/SETUP.md ssh/CHEATSHEET.md curl/CHEATSHEET.md \
  jq/CHEATSHEET.md git/CHEATSHEET.md ollama/CHEATSHEET.md; do
  [[ -s $guide ]]
done
while IFS= read -r markdown_file; do
  while IFS= read -r markdown_link; do
    markdown_link=${markdown_link#](}
    markdown_link=${markdown_link%)}
    case "$markdown_link" in
      http://*|https://*|mailto:*|\#*|/*) continue ;;
    esac
    link_target=${markdown_link%%#*}
    [[ -z $link_target ]] && continue
    if [[ ! -e $(dirname -- "$markdown_file")/$link_target ]]; then
      printf 'Broken relative Markdown link in %s: %s\n' "$markdown_file" "$markdown_link" >&2
      exit 1
    fi
  done < <(grep -oE '\]\([^)]+\)' "$markdown_file" || true)
done < <(find . -type f -name '*.md' -not -path './.git/*' -print)

if command -v tmux >/dev/null 2>&1; then
  printf 'Checking tmux standard key preservation...\n'
  stock_socket="shellcraft-stock-$$"
  configured_socket="shellcraft-configured-$$"
  cleanup_tmux_checks() {
    tmux -L "$stock_socket" kill-server >/dev/null 2>&1 || true
    tmux -L "$configured_socket" kill-server >/dev/null 2>&1 || true
  }
  trap cleanup_tmux_checks EXIT
  tmux -L "$stock_socket" -f /dev/null new-session -d -s check
  tmux -L "$configured_socket" -f "$repo_root/tmux/tmux.conf" new-session -d -s check
  diff \
    <(tmux -L "$stock_socket" list-keys) \
    <(tmux -L "$configured_socket" list-keys)
  [[ $(tmux -L "$configured_socket" show-options -gv prefix) == C-b ]]
  cleanup_tmux_checks
  trap - EXIT
fi

if command -v pwsh >/dev/null 2>&1; then
  printf 'Checking PowerShell syntax...\n'
  while IFS= read -r file; do
    # shellcheck disable=SC2016 # The single-quoted argument is PowerShell code.
    pwsh -NoProfile -Command \
      '$errors = $null; [void][Management.Automation.Language.Parser]::ParseFile($args[0], [ref]$null, [ref]$errors); if ($errors) { $errors | ForEach-Object { Write-Error $_ }; exit 1 }' \
      "$file"
  done < <(find . -type f -name '*.ps1' -not -path './.git/*' -print)
elif command -v pwsh.exe >/dev/null 2>&1 && command -v wslpath >/dev/null 2>&1; then
  printf 'Checking PowerShell syntax with PowerShell 7 for Windows...\n'
  pwsh.exe -NoProfile -File "$(wslpath -w "$repo_root/tools/check.ps1")"
elif command -v powershell.exe >/dev/null 2>&1; then
  printf 'Windows PowerShell 5 cannot reliably parse UTF-8 files without a BOM; skipping its parser check.\n'
else
  printf 'PowerShell not installed; skipping its parser check.\n'
fi

printf 'All available checks passed.\n'
