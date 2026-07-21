# Optional learning shortcuts. Enable in ~/.config/scripts/local.sh with:
# export SHELLCRAFT_ENABLE_SHORTCUTS=1
# shellcheck shell=bash

if [[ ${SHELLCRAFT_SHORTCUTS_LOADED:-} == "$$" ]]; then
  return 0
fi
typeset +x SHELLCRAFT_SHORTCUTS_LOADED 2>/dev/null || true
SHELLCRAFT_SHORTCUTS_LOADED=$$

_sc_expansion() {
  printf '\033[2m→ %s\033[0m\n' "$*" >&2
}

# Navigation aliases cannot print their expansion, but are listed by
# shortcuthelp and intentionally remain opt-in.
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'

ll() {
  _sc_expansion 'ls -lah' "$@"
  command ls -lah "$@"
}

la() {
  _sc_expansion 'ls -A' "$@"
  command ls -A "$@"
}

cls() {
  _sc_expansion clear
  clear
}

gs() {
  _sc_expansion 'git status --short --branch' "$@"
  git status --short --branch "$@"
}

ga() {
  _sc_expansion 'git add' "$@"
  git add "$@"
}

gcm() {
  _sc_expansion 'git commit' "$@"
  git commit "$@"
}

gd() {
  _sc_expansion 'git diff' "$@"
  git diff "$@"
}

glg() {
  _sc_expansion 'git log --graph --decorate --oneline --all -20' "$@"
  git log --graph --decorate --oneline --all -20 "$@"
}

gco() {
  _sc_expansion 'git switch' "$@"
  git switch "$@"
}
