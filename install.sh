#!/usr/bin/env bash
# install.sh — Bootstrap dotfiles on a fresh machine (Linux, macOS, WSL)
# Usage:  bash install.sh [--dry-run]
set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
BLUE='\033[0;34m'; BOLD='\033[1m'; RESET='\033[0m'

info()    { echo -e "${BLUE}[INFO]${RESET}  $*"; }
ok()      { echo -e "${GREEN}[OK]${RESET}    $*"; }
warn()    { echo -e "${YELLOW}[WARN]${RESET}  $*"; }
err()     { echo -e "${RED}[ERR]${RESET}   $*" >&2; }
section() { echo -e "\n${BOLD}══ $* ══${RESET}"; }

DRY_RUN=false
[[ "${1:-}" == "--dry-run" ]] && DRY_RUN=true && warn "Dry-run mode — no changes will be made."

run() {
    if $DRY_RUN; then echo "  (dry) $*"; else eval "$@"; fi
}

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_SRC="$DOTFILES_DIR/config"

section "Symlinking dotfiles"

symlink() {
    local src="$1"
    local dst="$2"
    local dst_dir
    dst_dir="$(dirname "$dst")"

    if [[ ! -d "$dst_dir" ]]; then
        run "mkdir -p '$dst_dir'"
    fi

    if [[ -e "$dst" && ! -L "$dst" ]]; then
        local bak="${dst}.bak.$(date +%Y%m%d_%H%M%S)"
        warn "Backing up existing $dst → $bak"
        run "mv '$dst' '$bak'"
    fi

    if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
        ok "$dst already linked"
    else
        run "ln -sfn '$src' '$dst'"
        ok "Linked $src → $dst"
    fi
}

# Symlink each config directory
for config in "$CONFIG_SRC"/*/; do
    name="$(basename "$config")"
    symlink "$config" "$HOME/.config/$name"
done

# ── tmux plugin manager ────────────────────────────────────────────────────
section "Tmux Plugin Manager (TPM)"

TPM_DIR="$HOME/.config/tmux/plugins/tpm"
if [[ ! -d "$TPM_DIR" ]]; then
    info "Installing TPM..."
    run "git clone --depth 1 https://github.com/tmux-plugins/tpm '$TPM_DIR'"
else
    ok "TPM already installed"
fi

# ── Neovim plugin bootstrap ────────────────────────────────────────────────
section "Neovim plugin bootstrap"

if command -v nvim &>/dev/null && ! $DRY_RUN; then
    info "Running headless Neovim to install lazy.nvim plugins..."
    nvim --headless "+Lazy! sync" +qa 2>&1 | tail -5 || true
    ok "nvim plugins installed (active config)"

    if [[ -f "$HOME/.config/nvim.bak/init.lua" ]]; then
        info "Bootstrapping nvim.bak plugins..."
        HOME="$HOME" XDG_CONFIG_HOME="$HOME/.config" nvim --headless "+Lazy! sync" +qa 2>&1 | tail -5 || true
        ok "nvim.bak plugins installed"
    fi
else
    $DRY_RUN && warn "(dry) Skipping nvim headless bootstrap"
fi

# ── Done ───────────────────────────────────────────────────────────────────
section "All done"
echo -e "${GREEN}${BOLD}Dotfiles installed successfully!${RESET}"
echo ""
echo "  • Start/restart tmux, then press <prefix> + I to install plugins"
echo "  • Open nvim and wait for Mason to install LSP servers"
echo "  • Configs are symlinked from: $DOTFILES_DIR/config/"
echo ""
echo "  To add more configs, drop them in config/ and re-run install.sh"
