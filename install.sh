#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Default options
DO_PACKAGES=1
DO_ZSH=1
DO_VIM=1
DO_TMUX=1
DRY_RUN=0

usage() {
  cat <<'EOF'
Usage: ./install.sh [OPTIONS]

Cross-platform dotfiles installer for macOS and Ubuntu/Linux.

Options:
  --links-only      Only create symlinks (skip packages, Prezto, Vim, and tmux installs)
  --skip-packages   Skip Homebrew / apt-get package installation
  --skip-zsh        Skip Prezto installation
  --skip-vim        Skip vim-plug and Vim plugin installation
  --skip-tmux       Skip TPM and tmux plugin installation
  --dry-run         Print actions without making any changes
  -h, --help        Show this help message
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --links-only)
      DO_PACKAGES=0
      DO_ZSH=0
      DO_VIM=0
      DO_TMUX=0
      ;;
    --skip-packages)
      DO_PACKAGES=0
      ;;
    --skip-zsh)
      DO_ZSH=0
      ;;
    --skip-vim)
      DO_VIM=0
      ;;
    --skip-tmux)
      DO_TMUX=0
      ;;
    --dry-run)
      DRY_RUN=1
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'Unknown option: %s\n\n' "$1" >&2
      usage >&2
      exit 1
      ;;
  esac
  shift
done

export DRY_RUN

# shellcheck source=scripts/common.sh
source "$DOTFILES_DIR/scripts/common.sh"
# shellcheck source=scripts/packages.sh
source "$DOTFILES_DIR/scripts/packages.sh"
# shellcheck source=scripts/prezto.sh
source "$DOTFILES_DIR/scripts/prezto.sh"
# shellcheck source=scripts/vim.sh
source "$DOTFILES_DIR/scripts/vim.sh"
# shellcheck source=scripts/tmux.sh
source "$DOTFILES_DIR/scripts/tmux.sh"

OS="$(detect_os)"
log_info "Detected OS: $OS"
log_info "Dotfiles directory: $DOTFILES_DIR"
[ "$DRY_RUN" = "1" ] && log_warn "Dry-run mode enabled; no changes will be made"

if [ "$DO_PACKAGES" = "1" ]; then
  log_info "Step 1/5: Checking system packages..."
  install_packages
fi

log_info "Step 2/5: Creating symlinks..."
backup_and_link "$DOTFILES_DIR/config/shell/.zshrc"     "$HOME/.zshrc"
backup_and_link "$DOTFILES_DIR/config/shell/.zpreztorc" "$HOME/.zpreztorc"
backup_and_link "$DOTFILES_DIR/config/shell/.aliases"   "$HOME/.aliases"
backup_and_link "$DOTFILES_DIR/config/vim/.vimrc"       "$HOME/.vimrc"
backup_and_link "$DOTFILES_DIR/config/tmux/.tmux.conf"  "$HOME/.tmux.conf"

if [ "$DO_ZSH" = "1" ]; then
  log_info "Step 3/5: Setting up Prezto (Zsh)..."
  setup_prezto
fi

if [ "$DO_VIM" = "1" ]; then
  log_info "Step 4/5: Setting up Vim plugins..."
  setup_vim
fi

if [ "$DO_TMUX" = "1" ]; then
  log_info "Step 5/5: Setting up tmux plugins..."
  setup_tmux
fi

printf '\n'
log_ok "Dotfiles setup complete!"
if [ "$BACKUP_USED" = "1" ]; then
  log_info "Previous config files were backed up to: $BACKUP_DIR"
fi

if command_exists zsh; then
  zsh_path="$(command -v zsh)"
  if [ "${SHELL:-}" != "$zsh_path" ]; then
    log_info "To make Zsh your default shell, run:"
    log_info "  chsh -s \"$zsh_path\""
  fi
fi
