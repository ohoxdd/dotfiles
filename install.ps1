# install.ps1 — Bootstrap dotfiles on Windows
# Usage: .\install.ps1 [-WhatIf]
param([switch]$WhatIf)

$ErrorActionPreference = "Stop"

function Write-Info { Write-Host "[INFO]   " -NoNewline -ForegroundColor Cyan; Write-Host $args[0] }
function Write-Ok    { Write-Host "[OK]     " -NoNewline -ForegroundColor Green; Write-Host $args[0] }
function Write-Warn { Write-Host "[WARN]   " -NoNewline -ForegroundColor Yellow; Write-Host $args[0] }
function Write-Err  { Write-Host "[ERR]    " -NoNewline -ForegroundColor Red; Write-Host $args[0] }

function Run {
    param([string]$Cmd)
    if ($WhatIf) {
        Write-Host "  (WhatIf) $Cmd" -ForegroundColor Gray
    } else {
        Invoke-Expression $Cmd
    }
}

$DOTFILES_DIR = if ($PSScriptRoot) { $PSScriptRoot } else { Get-Location }
$CONFIG_SRC = "$DOTFILES_DIR\config"

Write-Host ""
Write-Host "══ Symlinking dotfiles ═══════════════════════════════════════════" -ForegroundColor Magenta
Write-Host ""

# Linux/macOS configs use ~/.config/XXX. On Windows, map:
#   nvim      → $env:LOCALAPPDATA\nvim
#   nvim.bak  → $env:LOCALAPPDATA\nvim.bak
#   tmux      → $env:USERPROFILE\.config\tmux
$configMap = @{
    "nvim"     = "$env:LOCALAPPDATA\nvim"
    "nvim.bak" = "$env:LOCALAPPDATA\nvim.bak"
    "tmux"     = "$env:USERPROFILE\.config\tmux"
}

foreach ($entry in $configMap.GetEnumerator()) {
    $src = "$CONFIG_SRC\$($entry.Key)"
    $dst = $entry.Value

    if (-not (Test-Path $src)) {
        Write-Warn "Source not found: $src"
        continue
    }

    if (Test-Path $dst) {
        $item = Get-Item $dst
        if ($item.LinkType -eq "SymbolicLink" -and $item.Target -eq $src) {
            Write-Ok "$dst already linked"
            continue
        }
        $bak = "$dst.bak.$(Get-Date -Format 'yyyyMMdd_HHmmss')"
        Write-Warn "Backing up existing $dst → $bak"
        if (-not $WhatIf) { Move-Item $dst $bak }
    }
    Run "New-Item -ItemType SymbolicLink -Path '$dst' -Target '$src' -Force"
    Write-Ok "Linked $src → $dst"
}

# tmux plugin manager
Write-Host ""
Write-Host "══ Tmux Plugin Manager ═══════════════════════════════════════════" -ForegroundColor Magenta

$tpmDir = "$env:USERPROFILE\.config\tmux\plugins\tpm"
if (-not (Test-Path $tpmDir)) {
    Write-Info "Installing TPM..."
    Run "git clone --depth 1 https://github.com/tmux-plugins/tpm '$tpmDir'"
} else {
    Write-Ok "TPM already installed"
}

# Neovim bootstrap
Write-Host ""
Write-Host "══ Neovim Plugin Bootstrap ═══════════════════════════════════════" -ForegroundColor Magenta

if (Get-Command nvim -ErrorAction SilentlyContinue -and -not $WhatIf) {
    Write-Info "Running headless Neovim to install lazy.nvim plugins..."
    Run "nvim --headless `"+Lazy! sync`" +qa 2>&1 | Select-Object -Last 5"
    Write-Ok "Plugins installed"
} elseif ($WhatIf) {
    Write-Warn "(WhatIf) Skipping nvim bootstrap"
}

Write-Host ""
Write-Host "══════════════════════════════════════════════════════════════" -ForegroundColor Magenta
Write-Host "  All done! Your dotfiles are installed." -ForegroundColor Green
Write-Host ""
Write-Host "  Next steps:"
Write-Host "    • Start tmux, then press <prefix> + I to install plugins"
Write-Host "    • Open nvim and wait for LSP servers to install via Mason"
Write-Host "    • To add more configs, drop folders in config/ and re-run install.ps1"
Write-Host ""
