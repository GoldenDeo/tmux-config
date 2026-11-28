#!/usr/bin/env bash
# Bootstraps the terminal setup from this repo. Idempotent — safe to re-run after pulls.
#
#   tmux/tmux.conf  → ~/.tmux.conf          (always; tmux is the base)
#   TPM             → ~/.tmux/plugins/tpm
#   CLI deps        → scripts/install-deps.sh (fzf, zoxide, ~/.zshrc, sessionizer)
#   ghostty/        → ~/.config/ghostty     (only if Ghostty.app is installed)
#
# Usage: ./install.sh [--no-ghostty]

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TPM_DIR="$HOME/.tmux/plugins/tpm"
WITH_GHOSTTY=1

for arg in "$@"; do
    case "$arg" in
        --no-ghostty) WITH_GHOSTTY=0 ;;
        -h|--help) sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) printf 'Unknown option: %s\n' "$arg" >&2; exit 2 ;;
    esac
done

bold()  { printf '\033[1m%s\033[0m\n' "$*"; }
ok()    { printf '\033[32m✓\033[0m %s\n' "$*"; }
warn()  { printf '\033[33m!\033[0m %s\n' "$*"; }
info()  { printf '\033[36m→\033[0m %s\n' "$*"; }
die()   { printf '\033[31m✗\033[0m %s\n' "$*" >&2; exit 1; }

# link SOURCE TARGET — symlink, backing up whatever real file/dir is in the way.
link() {
    local src="$1" dst="$2"
    if [[ -L "$dst" ]]; then
        local current; current="$(readlink "$dst")"
        if [[ "$current" == "$src" ]]; then
            ok "$dst already linked"
            return
        fi
        warn "Replacing symlink $dst (was → $current)"
        rm "$dst"
    elif [[ -e "$dst" ]]; then
        local backup; backup="$dst.bak.$(date +%Y%m%d-%H%M%S)"
        warn "Existing $dst — backing up to $backup"
        mv "$dst" "$backup"
    fi
    mkdir -p "$(dirname "$dst")"
    ln -s "$src" "$dst"
    ok "Linked $dst → $src"
}

[[ -f "$REPO_DIR/tmux/tmux.conf" ]] || die "Source not found: $REPO_DIR/tmux/tmux.conf"
command -v tmux >/dev/null 2>&1 || die "tmux not installed. Run: brew install tmux"

bold "Installing terminal config"
info "Repo: $REPO_DIR"

# 1) tmux config
bold "tmux"
link "$REPO_DIR/tmux/tmux.conf" "$HOME/.tmux.conf"

# 2) TPM (Tmux Plugin Manager)
if [[ -d "$TPM_DIR/.git" ]]; then
    info "Updating TPM"
    git -C "$TPM_DIR" pull --ff-only --quiet || warn "TPM pull failed (offline?) — continuing"
    ok "TPM ready ($TPM_DIR)"
else
    info "Cloning TPM into $TPM_DIR"
    mkdir -p "$(dirname "$TPM_DIR")"
    git clone --depth 1 https://github.com/tmux-plugins/tpm "$TPM_DIR"
    ok "TPM installed"
fi

# 3) CLI deps + shell integration (fzf, zoxide, sessionizer)
bold "CLI deps"
"$REPO_DIR/scripts/install-deps.sh" || warn "Dependency setup had issues — see output above"

# 4) Ghostty (optional front-end)
GHOSTTY_APP=""
for app in /Applications/Ghostty.app "$HOME/Applications/Ghostty.app"; do
    if [[ -d "$app" ]]; then GHOSTTY_APP="$app"; break; fi
done

if [[ $WITH_GHOSTTY -eq 0 ]]; then
    info "Ghostty skipped (--no-ghostty)"
elif [[ -z "$GHOSTTY_APP" ]]; then
    info "Ghostty not installed — skipping (brew install --cask ghostty to add it)"
else
    bold "Ghostty"
    # Link the whole folder: relative config-file includes need it.
    link "$REPO_DIR/ghostty" "$HOME/.config/ghostty"

    # Ghostty on macOS also reads this file. Keep a single source of truth.
    APPSUPPORT_CFG="$HOME/Library/Application Support/com.mitchellh.ghostty/config.ghostty"
    if [[ -e "$APPSUPPORT_CFG" && ! -L "$APPSUPPORT_CFG" ]]; then
        backup="$APPSUPPORT_CFG.bak.$(date +%Y%m%d-%H%M%S)"
        warn "Moving aside $APPSUPPORT_CFG → $backup (repo config is used instead)"
        mv "$APPSUPPORT_CFG" "$backup"
    fi

    if "$GHOSTTY_APP/Contents/MacOS/ghostty" +validate-config >/dev/null 2>&1; then
        ok "Ghostty config valid — reload with Cmd+Shift+, (new windows pick up tmux mode)"
    else
        warn "Ghostty reports config errors: run  ghostty +validate-config"
    fi
fi

# 5) Reload running tmux if any
if tmux info >/dev/null 2>&1; then
    tmux source-file "$HOME/.tmux.conf"
    ok "Reloaded running tmux server"
else
    info "No tmux server running — nothing to reload"
fi

echo
bold "Done."
echo "Next steps:"
echo "  1. Start tmux:       tmux   (or just open Ghostty — it attaches to session 'main')"
echo "  2. Install plugins:  press  Ctrl+a  then  Shift+I  (capital I)"
echo "  3. Reload anytime:   Ctrl+a  then  r"
