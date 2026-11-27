#!/usr/bin/env bash
# install-deps.sh — CLI dependencies + shell wiring for this tmux setup.
# Idempotent: safe to re-run after pulls.
#
#   fzf, zoxide                       installed via Homebrew (skipped if present)
#   ~/.zshrc                          sources scripts/shell-integration.zsh
#   ~/.local/bin/tmux-sessionizer     symlink to scripts/tmux-sessionizer
#
# Run directly, or it is invoked automatically by ../install.sh.

set -euo pipefail

SCRIPTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

ok()   { printf '\033[32m✓\033[0m %s\n' "$*"; }
info() { printf '\033[36m→\033[0m %s\n' "$*"; }
warn() { printf '\033[33m!\033[0m %s\n' "$*"; }
die()  { printf '\033[31m✗\033[0m %s\n' "$*" >&2; exit 1; }

command -v brew >/dev/null 2>&1 || die "Homebrew not found — install it from https://brew.sh"

# 1) CLI tools
for pkg in fzf zoxide; do
    if command -v "$pkg" >/dev/null 2>&1; then
        ok "$pkg already installed"
    else
        info "Installing $pkg"
        brew install "$pkg"
        ok "$pkg installed"
    fi
done

# 2) Wire shell-integration.zsh into ~/.zshrc (guarded by markers, added once)
ZSHRC="$HOME/.zshrc"
SI="$SCRIPTS_DIR/shell-integration.zsh"
MARKER_BEGIN="# >>> tmux-config shell integration >>>"
MARKER_END="# <<< tmux-config shell integration <<<"

if [[ -f "$ZSHRC" ]] && grep -qF "$MARKER_BEGIN" "$ZSHRC"; then
    ok "~/.zshrc already sources shell-integration.zsh"
else
    info "Adding shell integration to ~/.zshrc"
    {
        printf '\n%s\n' "$MARKER_BEGIN"
        printf '[[ -f "%s" ]] && source "%s"\n' "$SI" "$SI"
        printf '%s\n' "$MARKER_END"
    } >>"$ZSHRC"
    ok "~/.zshrc updated"
fi

# 3) Put the sessionizer on $PATH
mkdir -p "$HOME/.local/bin"
ln -sfn "$SCRIPTS_DIR/tmux-sessionizer" "$HOME/.local/bin/tmux-sessionizer"
ok "tmux-sessionizer linked into ~/.local/bin"

echo
ok "Dependencies ready. Open a new shell (or: source ~/.zshrc) to load fzf/zoxide."
