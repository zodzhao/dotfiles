# ==============================================================================
# Zsh configuration (cross-platform: macOS & Linux/Ubuntu)
# ==============================================================================

# Load Prezto if installed
if [[ -s "${ZDOTDIR:-$HOME}/.zprezto/init.zsh" ]]; then
  source "${ZDOTDIR:-$HOME}/.zprezto/init.zsh"
fi

# ------------------------------------------------------------------------------
# Environment & PATH
# ------------------------------------------------------------------------------
export EDITOR="vim"
export VISUAL="vim"

# Add user-local bin directories if present
for _dir in "$HOME/.local/bin" "$HOME/bin"; do
  if [[ -d "$_dir" && ":$PATH:" != *":$_dir:"* ]]; then
    export PATH="$_dir:$PATH"
  fi
done
unset _dir

# ------------------------------------------------------------------------------
# OS-specific configuration
# ------------------------------------------------------------------------------
case "$(uname -s)" in
  Darwin)
    # Initialize Homebrew (Apple Silicon or Intel)
    if [[ -x "/opt/homebrew/bin/brew" ]]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -x "/usr/local/bin/brew" ]]; then
      eval "$(/usr/local/bin/brew shellenv)"
    fi
    ;;
  Linux)
    # Enable color support for ls/grep on Ubuntu/Linux when dircolors is available
    if command -v dircolors >/dev/null 2>&1; then
      eval "$(dircolors -b)"
    fi
    ;;
esac

# ------------------------------------------------------------------------------
# History
# ------------------------------------------------------------------------------
HISTSIZE=50000
SAVEHIST=50000
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_SAVE_NO_DUPS
setopt SHARE_HISTORY

# ------------------------------------------------------------------------------
# Shared aliases & local machine overrides (untracked)
# ------------------------------------------------------------------------------
[[ -f "$HOME/.aliases" ]] && source "$HOME/.aliases"
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
