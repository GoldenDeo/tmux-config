#!/usr/bin/env bash
# Removes the symlinks created by install.sh (only those pointing into this repo).
# Does NOT delete TPM/plugin data (~/.tmux/), the ~/.zshrc block, or *.bak.* backups.

set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

unlink_if_ours() {
    local src="$1" dst="$2"
    if [[ -L "$dst" ]] && [[ "$(readlink "$dst")" == "$src" ]]; then
        rm "$dst"
        printf '\033[32m✓\033[0m Symlink removed: %s\n' "$dst"
    else
        printf '\033[33m!\033[0m %s is not a symlink to this repo — nothing to do.\n' "$dst"
    fi
}

unlink_if_ours "$REPO_DIR/tmux/tmux.conf" "$HOME/.tmux.conf"
for script in "$REPO_DIR"/tmux/bin/*; do
    unlink_if_ours "$script" "$HOME/.local/bin/$(basename "$script")"
done
unlink_if_ours "$REPO_DIR/ghostty" "$HOME/.config/ghostty"

GITCFG="$REPO_DIR/git/gitconfig"
if git config --global --get-all include.path 2>/dev/null | grep -qxF "$GITCFG"; then
    git config --global --fixed-value --unset include.path "$GITCFG"
    printf '\033[32m✓\033[0m Removed git/gitconfig include from ~/.gitconfig\n'
fi

echo "  Kept: ~/.tmux/ (TPM + plugins), the tmux-config block in ~/.zshrc, any *.bak.* backups."
