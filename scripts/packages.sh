#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/common.sh
source "$SCRIPT_DIR/common.sh"

install_packages() {
  local os
  os="$(detect_os)"

  local required_cmds=(git curl zsh vim tmux)
  local missing=()
  local cmd

  for cmd in "${required_cmds[@]}"; do
    if ! command_exists "$cmd"; then
      missing+=("$cmd")
    fi
  done

  if [ "${#missing[@]}" -eq 0 ]; then
    log_ok "All core packages already installed (${required_cmds[*]})"
    return 0
  fi

  log_info "Missing packages: ${missing[*]}"

  case "$os" in
    macos)
      # Ensure Homebrew is on PATH if installed in standard locations
      if ! command_exists brew; then
        if [ -x /opt/homebrew/bin/brew ]; then
          eval "$(/opt/homebrew/bin/brew shellenv)"
        elif [ -x /usr/local/bin/brew ]; then
          eval "$(/usr/local/bin/brew shellenv)"
        fi
      fi

      if ! command_exists brew; then
        log_warn "Homebrew is not installed. Install it first from https://brew.sh/ then re-run:"
        log_warn '  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
        return 0
      fi

      log_info "Installing missing packages via Homebrew..."
      run_cmd brew install "${missing[@]}"
      ;;

    ubuntu)
      if ! command_exists apt-get; then
        log_warn "apt-get not found; please install manually: ${missing[*]}"
        return 0
      fi

      local sudo_prefix=()
      if [ "${EUID:-$(id -u)}" -ne 0 ]; then
        if command_exists sudo; then
          sudo_prefix=(sudo)
        else
          log_warn "sudo not available; please install as root: apt-get install -y ${missing[*]}"
          return 0
        fi
      fi

      log_info "Installing missing packages via apt-get..."
      if [ "${#sudo_prefix[@]}" -gt 0 ]; then
        run_cmd "${sudo_prefix[@]}" apt-get update
        run_cmd "${sudo_prefix[@]}" apt-get install -y "${missing[@]}"
      else
        run_cmd apt-get update
        run_cmd apt-get install -y "${missing[@]}"
      fi
      ;;

    *)
      log_warn "Unsupported OS ($os) for automatic package install. Please install manually: ${missing[*]}"
      ;;
  esac
}

if [ "${BASH_SOURCE[0]}" = "$0" ]; then
  install_packages
fi
