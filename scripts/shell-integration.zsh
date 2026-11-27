# shell-integration.zsh — sourced from ~/.zshrc (wired up by scripts/install-deps.sh).
# Enables the CLI tooling this tmux/WezTerm setup relies on. See CHEATSHEET.md.

# Default editor for terminal tools (tmux `prefix E` capture-to-editor, git, …)
export EDITOR="${EDITOR:-vim}"

# fzf — fuzzy finder.  Ctrl-R history · Ctrl-T files · Alt-C cd-into-dir
command -v fzf >/dev/null && source <(fzf --zsh)

# zoxide — smart cd.  `z <part-of-path>` jumps · `zi` picks interactively
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"

# OSC 133 prompt marks — let tmux/WezTerm jump between command prompts
if [[ -z "$_OSC133_LOADED" ]]; then
  _OSC133_LOADED=1
  autoload -Uz add-zsh-hook
  _osc133_precmd()  { print -Pn '\e]133;A\e\\'; }
  _osc133_preexec() { print -Pn '\e]133;C\e\\'; }
  add-zsh-hook precmd  _osc133_precmd
  add-zsh-hook preexec _osc133_preexec
fi
