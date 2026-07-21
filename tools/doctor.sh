#!/usr/bin/env bash
# Read-only portability and installation audit for Bash/Zsh/WSL/macOS/Linux.
set -u

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
warnings=0

heading() { printf '\n%s\n' "$1"; }
ok() { printf '  [ok]   %s\n' "$1"; }
warn() { printf '  [warn] %s\n' "$1"; warnings=$((warnings + 1)); }
info() { printf '  [info] %s\n' "$1"; }

heading 'Shellcraft doctor (read-only)'
info "repository: $repo_root"
info "current shell process: ${BASH_VERSION:+bash}${ZSH_VERSION:+zsh}"
info "login shell: ${SHELL:-unknown}"

heading 'Core commands'
for command_name in bash zsh git ssh curl grep find sed awk tmux docker jq rg fzf zoxide shellcheck code; do
  if command -v "$command_name" >/dev/null 2>&1; then
    ok "$command_name"
  else
    warn "$command_name is not available in this shell"
  fi
done
for command_pair in 'fd:fdfind' 'bat:batcat'; do
  preferred=${command_pair%%:*}
  alternate=${command_pair#*:}
  if command -v "$preferred" >/dev/null 2>&1; then
    ok "$preferred"
  elif command -v "$alternate" >/dev/null 2>&1; then
    info "$preferred is named $alternate on this distribution (not aliased by this repo)"
  else
    warn "$preferred/$alternate is not available"
  fi
done

heading 'Repository integration'
if [[ ${SCRIPTS_HOME:-} == "$repo_root" ]]; then
  ok 'SCRIPTS_HOME points to this repository'
else
  warn 'SCRIPTS_HOME is unset or points elsewhere; restart after running ./install.sh'
fi
for directory in "$repo_root/bash" "$repo_root/tools"; do
  case ":${PATH:-}:" in
    *":$directory:"*) ok "$directory is on PATH" ;;
    *) warn "$directory is not on PATH" ;;
  esac
done
for target in "$HOME/.bashrc" "$HOME/.zshrc" "$HOME/.tmux.conf"; do
  if [[ -f $target ]] && grep -qF '# >>> shellcraft scripts >>>' "$target"; then
    ok "managed loader present in $target"
  else
    info "managed loader absent from $target"
  fi
done

heading 'PATH portability'
duplicate_path=$(
  printf '%s' "${PATH:-}" | tr ':' '\n' |
    awk 'NF { count[$0]++ } END { for (item in count) if (count[item] > 1) print item " (" count[item] " times)" }' |
    sort
)
if [[ -z $duplicate_path ]]; then
  ok 'PATH contains no exact duplicate entries'
else
  warn 'PATH contains duplicate entries:'
  while IFS= read -r item; do printf '         %s\n' "$item"; done <<< "$duplicate_path"
fi

heading 'Existing customization layers'
zshrc=$HOME/.zshrc
if [[ -f $zshrc ]]; then
  for check in \
    'oh-my-zsh:Oh My Zsh' \
    'powerlevel10k:Powerlevel10k' \
    'zsh-autosuggestions:zsh-autosuggestions' \
    'zsh-syntax-highlighting:zsh-syntax-highlighting' \
    'zoxide init:zoxide shell integration' \
    'starship init:Starship prompt integration'; do
    pattern=${check%%:*}
    label=${check#*:}
    if grep -qiF "$pattern" "$zshrc"; then info "$label detected in ~/.zshrc"; fi
  done
  alias_count=$(grep -Ec '^[[:space:]]*alias[[:space:]]+' "$zshrc" 2>/dev/null || true)
  if ((alias_count > 0)); then info "$alias_count alias declaration(s) detected in ~/.zshrc"; fi
fi
if [[ -f $HOME/.tmux.conf ]]; then
  if grep -Eq '^[[:space:]]*(set(-option)?[[:space:]]+-g[[:space:]]+prefix|unbind(-key)?|bind(-key)?)' "$HOME/.tmux.conf"; then
    warn "$HOME/.tmux.conf contains key/prefix customization outside the repo; inspect with tmux list-keys"
  fi
  if grep -Eq '^[[:space:]]*set(-option)?[[:space:]]+-g[[:space:]]+mouse[[:space:]]+on' "$HOME/.tmux.conf"; then
    info 'mouse mode is enabled by the existing ~/.tmux.conf (the repo leaves it stock/off)'
  fi
fi

heading 'Credential hygiene'
secret_findings=0
for target in "$HOME/.bashrc" "$HOME/.zshrc" "$HOME/.profile" "$HOME/.config/scripts/local.sh"; do
  [[ -f $target ]] || continue
  while IFS=: read -r line_number content; do
    if [[ $content =~ ^[[:space:]]*(export[[:space:]]+)?([A-Za-z_][A-Za-z0-9_]*(TOKEN|SECRET|PASSWORD|PASSWD|API_KEY|PRIVATE_KEY)[A-Za-z0-9_]*)[[:space:]]*= ]]; then
      printf '  [warn] possible plaintext credential: %s:%s (%s; value redacted)\n' \
        "$target" "$line_number" "${BASH_REMATCH[2]}"
      secret_findings=$((secret_findings + 1))
      warnings=$((warnings + 1))
    fi
  done < <(grep -En '^[[:space:]]*(export[[:space:]]+)?[A-Za-z_][A-Za-z0-9_]*(TOKEN|SECRET|PASSWORD|PASSWD|API_KEY|PRIVATE_KEY)[A-Za-z0-9_]*[[:space:]]*=' "$target" 2>/dev/null || true)
done
if ((secret_findings == 0)); then ok 'no obvious credential assignments found in inspected startup files'; fi

heading 'Git identity'
if command -v git >/dev/null 2>&1; then
  if git config --global --get user.name >/dev/null && git config --global --get user.email >/dev/null; then
    ok 'global Git user.name and user.email are set (values not displayed)'
  else
    info 'global Git identity is incomplete; see git/CHEATSHEET.md'
  fi
fi

printf '\nDoctor finished with %d warning(s). No files were changed.\n' "$warnings"
printf 'Review warnings; missing optional tools do not make the repository unusable.\n'
