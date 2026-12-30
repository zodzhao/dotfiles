#!/usr/bin/env bash
# Shared helper functions for dotfiles installation (Bash 3.2+ compatible for macOS & Ubuntu)

if [ -n "${_DOTFILES_COMMON_LOADED:-}" ]; then
  return 0
fi
_DOTFILES_COMMON_LOADED=1

DRY_RUN="${DRY_RUN:-0}"
BACKUP_DIR="${BACKUP_DIR:-}"
BACKUP_USED="${BACKUP_USED:-0}"

log_info() {
  printf '[INFO] %s\n' "$*"
}

log_ok() {
  printf '[ OK ] %s\n' "$*"
}

log_warn() {
  printf '[WARN] %s\n' "$*" >&2
}

log_error() {
  printf '[ERR ] %s\n' "$*" >&2
}

command_exists() {
  command -v "$1" >/dev/null 2>&1
}

detect_os() {
  case "$(uname -s)" in
    Darwin)
      printf 'macos\n'
      ;;
    Linux)
      if [ -f /etc/os-release ]; then
        # shellcheck disable=SC1091
        . /etc/os-release
        case "${ID:-}:${ID_LIKE:-}" in
          *ubuntu*|*debian*)
            printf 'ubuntu\n'
            return
            ;;
        esac
      fi
      printf 'linux\n'
      ;;
    *)
      printf 'unknown\n'
      ;;
  esac
}

run_cmd() {
  if [ "$DRY_RUN" = "1" ]; then
    printf '[DRY ]'
    for arg in "$@"; do
      printf ' %q' "$arg"
    done
    printf '\n'
  else
    "$@"
  fi
}

backup_and_link() {
  local src="$1"
  local dst="$2"
  local current_target=""

  if [ ! -e "$src" ]; then
    log_error "Source does not exist: $src"
    return 1
  fi

  # Already pointing to the exact source
  if [ -L "$dst" ]; then
    current_target="$(readlink "$dst")"
    if [ "$current_target" = "$src" ]; then
      log_ok "Already linked: $dst -> $src"
      return 0
    fi
  fi

  # Ensure destination parent directory exists
  local dst_dir
  dst_dir="$(dirname "$dst")"
  if [ ! -d "$dst_dir" ]; then
    run_cmd mkdir -p "$dst_dir"
  fi

  # Back up any existing file, directory, or conflicting symlink
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    if [ -z "$BACKUP_DIR" ]; then
      BACKUP_DIR="$HOME/.dotfiles_backup/$(date +%Y%m%d_%H%M%S)"
    fi
    local rel_path="${dst#"$HOME"/}"
    local backup_path="$BACKUP_DIR/$rel_path"
    log_warn "Backing up existing $dst -> $backup_path"
    run_cmd mkdir -p "$(dirname "$backup_path")"
    run_cmd mv "$dst" "$backup_path"
    BACKUP_USED=1
  fi

  log_ok "Linking $dst -> $src"
  run_cmd ln -s "$src" "$dst"
}
