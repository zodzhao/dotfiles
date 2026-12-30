#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$SCRIPT_DIR/common.sh"

setup_prezto() {
  local zdotdir="${ZDOTDIR:-$HOME}"
  local prezto_dir="$zdotdir/.zprezto"

  if ! command_exists git; then
    log_warn "git not found; skipping Prezto setup"
    return 0
  fi

  if [ -d "$prezto_dir/.git" ]; then
    log_ok "Prezto already installed at $prezto_dir"
  elif [ -e "$prezto_dir" ]; then
    log_warn "$prezto_dir exists and is not a git repo; skipping clone"
    return 0
  else
    log_info "Cloning Prezto into $prezto_dir..."
    run_cmd git clone --recursive https://github.com/sorin-ionescu/prezto.git "$prezto_dir"
  fi

  # Link auxiliary Prezto runcoms only if not already present
  # (.zshrc and .zpreztorc are managed directly by this dotfiles repo)
  local runcom src dst
  for runcom in zlogin zlogout zprofile zshenv; do
    src="$prezto_dir/runcoms/$runcom"
    dst="$zdotdir/.$runcom"
    if [ -e "$dst" ] || [ -L "$dst" ]; then
      log_ok "Keeping existing $dst"
    elif [ -f "$src" ] || [ "$DRY_RUN" = "1" ]; then
      log_ok "Linking $dst -> $src"
      run_cmd ln -s "$src" "$dst"
    fi
  done
}

if [ "${BASH_SOURCE[0]}" = "$0" ]; then
  setup_prezto
fi
