# dotfiles

Cross-platform dotfiles for **macOS** and **Ubuntu / Linux** servers (Zsh + Prezto, Vim + vim-plug, tmux + TPM/resurrect).

## Quick Start

Clone anywhere (the installer detects its own path automatically) and run `./install.sh`:

```bash
git clone https://github.com/zodzhao/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

On a fresh Ubuntu server, if Zsh is not yet your login shell, switch to it afterwards:

```bash
chsh -s "$(command -v zsh)"
```

## Installer Options

`install.sh` is idempotent and automatically backs up any existing files to `~/.dotfiles_backup/<timestamp>/` before creating symlinks.

| Flag | Description |
| --- | --- |
| `--links-only` | Only create symlinks (no package or plugin downloads) |
| `--skip-packages` | Skip Homebrew (`macOS`) / `apt-get` (`Ubuntu`) package checks |
| `--skip-zsh` | Skip Prezto installation |
| `--skip-vim` | Skip `vim-plug` and Vim plugin installation |
| `--skip-tmux` | Skip TPM and tmux plugin installation |
| `--dry-run` | Preview every action without modifying anything |
| `-h`, `--help` | Show usage information |

Examples:

```bash
# Preview changes without modifying anything
./install.sh --dry-run

# Link dotfiles only on a restricted server (no sudo / no network)
./install.sh --links-only

# Skip system package installation
./install.sh --skip-packages
```

## Repository Structure

```text
.
├── install.sh                 # Main cross-platform installer
├── config/
│   ├── shell/
│   │   ├── .zshrc             # Cross-platform Zsh config (macOS Homebrew + Linux)
│   │   ├── .zpreztorc         # Prezto modules and prompt theme
│   │   └── .aliases           # Shared aliases (OS-aware ls, git, tmux)
│   ├── tmux/
│   │   └── .tmux.conf         # Tmux config with vi keys, OSC 52 clipboard, TPM + resurrect
│   └── vim/
│       └── .vimrc             # Vim config with vim-plug and cross-platform clipboard
└── scripts/
    ├── common.sh              # Shared helpers (OS detection, backups, symlinking)
    ├── packages.sh            # Installs missing git/curl/zsh/vim/tmux (brew / apt-get)
    ├── prezto.sh              # Installs sorin-ionescu/prezto
    ├── tmux.sh                # Installs TPM and tmux plugins
    └── vim.sh                 # Installs vim-plug and runs :PlugInstall
```

## Machine-Specific Overrides

Keep machine-specific configuration (conda/miniconda init, CUDA paths, work tokens, iTerm2 integration, etc.) outside git using these untracked local files — they are automatically sourced if present:

- `~/.zshrc.local`
- `~/.vimrc.local`
- `~/.tmux.conf.local`

## Handy Shortcuts

- **Vim**: `<C-n>` toggles NERDTree; `:PlugUpdate` updates plugins.
- **Tmux**:
  - `Prefix + |` / `Prefix + -` split panes horizontally / vertically in the current directory
  - `Prefix + h/j/k/l` navigate panes; `Prefix + H/J/K/L` resize panes
  - `Prefix + r` reloads `~/.tmux.conf`
  - `Prefix + Ctrl-s` / `Prefix + Ctrl-r` saves / restores sessions (`tmux-resurrect`)
  - `Prefix + I` / `Prefix + U` installs / updates TPM plugins
- **Prezto**: Change the prompt theme in `config/shell/.zpreztorc` (`zstyle ':prezto:module:prompt' theme '...'`) or override it in `~/.zshrc.local`.
