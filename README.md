# ohox/dotfiles

![OS](https://img.shields.io/badge/os-linux%20%7C%20macos%20%7C%20wsl-blue)
![neovim](https://img.shields.io/badge/editor-neovim-green)
![tmux](https://img.shields.io/badge/multiplexer-tmux-yellow)

Dotfiles for my daily driver — a curated set of configs for **Neovim** (LazyVim) and **Tmux**. Designed to be clean, fast, and portable across Linux, macOS, and WSL.

## Quick Install

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/ohoxdd/dotfiles/main/install.sh)
```

Or clone and run manually:

```bash
git clone git@github.com:ohoxdd/dotfiles.git ~/.dotfiles
~/.dotfiles/install.sh
```

## What's inside

| Directory | What it does |
|---|---|
| `config/nvim/` | LazyVim-based Neovim config |
| `config/tmux/` | Tmux config with TPM plugin support |

The installer will:
- Symlink each config directory into `~/.config/`
- Install Tmux Plugin Manager (TPM)
- Bootstrap LazyVim plugins headlessly

## Post-install

- **Tmux**: Start tmux and press `<prefix> + I` to install plugins
- **Neovim**: Open nvim; Mason will install LSP servers automatically

## Manual symlinks

```bash
stow -t ~ -d config nvim tmux
```

Or run `install.sh` again — it's idempotent.
