#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$SCRIPT_DIR/common.sh"

setup_vim() {
  local plug_file="$HOME/.vim/autoload/plug.vim"

  if ! command_exists curl; then
    log_warn "curl not found; skipping vim-plug download"
    return 0
  fi

  if [ -f "$plug_file" ]; then
    log_ok "vim-plug already installed at $plug_file"
  else
    log_info "Installing vim-plug..."
    run_cmd curl -fLo "$plug_file" --create-dirs \
      https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
  fi

  if ! command_exists vim; then
    log_warn "vim not found; skipping plugin installation"
    return 0
  fi

  if [ -f "$HOME/.vimrc" ] || [ "$DRY_RUN" = "1" ]; then
    log_info "Installing Vim plugins via vim-plug..."
    if [ "$DRY_RUN" = "1" ]; then
      run_cmd vim -Nu "$HOME/.vimrc" +PlugInstall +qall
    else
      vim -Nu "$HOME/.vimrc" +PlugInstall +qall </dev/null
    fi
    log_ok "Vim plugins installed"
  fi
}

if [ "${BASH_SOURCE[0]}" = "$0" ]; then
  setup_vim
fi
