#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$SCRIPT_DIR/common.sh"

setup_tmux() {
  local tpm_dir="$HOME/.tmux/plugins/tpm"

  if ! command_exists git; then
    log_warn "git not found; skipping tmux plugin setup"
    return 0
  fi

  if [ -d "$tpm_dir/.git" ]; then
    log_ok "TPM (Tmux Plugin Manager) already installed at $tpm_dir"
  elif [ -e "$tpm_dir" ]; then
    log_warn "$tpm_dir exists and is not a git repo; skipping clone"
    return 0
  else
    log_info "Installing TPM (Tmux Plugin Manager)..."
    run_cmd mkdir -p "$(dirname "$tpm_dir")"
    run_cmd git clone https://github.com/tmux-plugins/tpm "$tpm_dir"
  fi

  if [ -x "$tpm_dir/bin/install_plugins" ] || [ "$DRY_RUN" = "1" ]; then
    log_info "Installing tmux plugins (including tmux-resurrect)..."
    run_cmd env TMUX_PLUGIN_MANAGER_PATH="$HOME/.tmux/plugins/" "$tpm_dir/bin/install_plugins"
    log_ok "Tmux plugins installed"
  fi
}

if [ "${BASH_SOURCE[0]}" = "$0" ]; then
  setup_tmux
fi
