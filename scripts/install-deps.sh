#!/usr/bin/env bash
# install-deps.sh — CLI dependencies + shell wiring for this tmux setup.
# Idempotent: safe to re-run after pulls (and after files move inside the repo).
#
#   fzf, zoxide                       installed via Homebrew (skipped if present)
#   ~/.zshrc                          sources shell/shell-integration.zsh
#   ~/.local/bin/<script>             symlinks to every tmux/bin/* (sessionizer, grab, git-branch)
#   ~/.gitconfig                      [include] of git/gitconfig (diff/merge readability)
#
# Run directly, or it is invoked automatically by ../install.sh.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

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

# 2) Wire shell-integration.zsh into ~/.zshrc (guarded by markers).
#    If the block exists but points at an old path, rewrite it in place.
ZSHRC="$HOME/.zshrc"
SI="$REPO_DIR/shell/shell-integration.zsh"
MARKER_BEGIN="# >>> tmux-config shell integration >>>"
MARKER_END="# <<< tmux-config shell integration <<<"
LINE="[[ -f \"$SI\" ]] && source \"$SI\""

if [[ -f "$ZSHRC" ]] && grep -qF "$MARKER_BEGIN" "$ZSHRC"; then
    if grep -qF "$LINE" "$ZSHRC"; then
        ok "~/.zshrc already sources shell-integration.zsh"
    else
        info "Updating shell-integration path in ~/.zshrc"
        cp "$ZSHRC" "$ZSHRC.bak.$(date +%Y%m%d-%H%M%S)"
        tmp="$(mktemp)"
        awk -v b="$MARKER_BEGIN" -v e="$MARKER_END" -v l="$LINE" '
            $0 == b { print; print l; skip = 1; next }
            $0 == e { skip = 0 }
            !skip   { print }
        ' "$ZSHRC" >"$tmp"
        # Write through (not mv) so a symlinked ~/.zshrc stays a symlink.
        cat "$tmp" >"$ZSHRC"
        rm -f "$tmp"
        ok "~/.zshrc updated (backup kept next to it)"
    fi
else
    info "Adding shell integration to ~/.zshrc"
    printf '\n%s\n%s\n%s\n' "$MARKER_BEGIN" "$LINE" "$MARKER_END" >>"$ZSHRC"
    ok "~/.zshrc updated"
fi

# 3) Put the tmux helper scripts on $PATH (tmux.conf calls them via ~/.local/bin too)
mkdir -p "$HOME/.local/bin"
for script in "$REPO_DIR"/tmux/bin/*; do
    ln -sfn "$script" "$HOME/.local/bin/$(basename "$script")"
    ok "$(basename "$script") linked into ~/.local/bin"
done

# 4) Git diff/merge settings — included, not copied, so ~/.gitconfig stays yours
GITCFG="$REPO_DIR/git/gitconfig"
if git config --global --get-all include.path 2>/dev/null | grep -qxF "$GITCFG"; then
    ok "~/.gitconfig already includes git/gitconfig"
else
    git config --global --add include.path "$GITCFG"
    ok "~/.gitconfig now includes git/gitconfig"
fi

echo
ok "Dependencies ready. Open a new shell (or: source ~/.zshrc) to load fzf/zoxide."
