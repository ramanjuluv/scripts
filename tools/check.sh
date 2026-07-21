#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
cd "$repo_root"

printf 'Checking Bash syntax...\n'
while IFS= read -r file; do
  bash -n "$file"
done < <(find . -type f -name '*.sh' -not -path './.git/*' -print)

if command -v zsh >/dev/null 2>&1; then
  printf 'Checking shared profile with Zsh...\n'
  zsh -n bash/profile.sh
fi

if command -v shellcheck >/dev/null 2>&1; then
  printf 'Running ShellCheck...\n'
  mapfile -t shell_files < <(find . -type f -name '*.sh' -not -path './.git/*' -print)
  shellcheck "${shell_files[@]}"
else
  printf 'ShellCheck not installed; skipping lint.\n'
fi

if command -v pwsh >/dev/null 2>&1; then
  printf 'Checking PowerShell syntax...\n'
  while IFS= read -r file; do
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
