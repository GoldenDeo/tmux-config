# shell-integration.zsh — sourced from ~/.zshrc (wired up by scripts/install-deps.sh).
# Enables the CLI tooling this tmux (+ optional Ghostty) setup relies on. See CHEATSHEET.md.

# Default editor for terminal tools (tmux `prefix E` capture-to-editor, git, …)
export EDITOR="${EDITOR:-vim}"

# History — oh-my-zsh already shares it across panes; on top of that keep
# only the latest copy of a repeated command, and save as much as we keep.
setopt HIST_IGNORE_ALL_DUPS
SAVEHIST=$HISTSIZE

# fzf — fuzzy finder.  Ctrl-R history · Ctrl-T files · Alt-C cd-into-dir
command -v fzf >/dev/null && source <(fzf --zsh)

# zoxide — smart cd.  `z <part-of-path>` jumps · `zi` picks interactively
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"

# OSC 133 prompt marks — let tmux jump between command prompts (prefix [ then { / }).
# Skipped in a bare Ghostty shell: Ghostty injects its own OSC 133 there, and
# doubling the marks would confuse its jump_to_prompt. Inside tmux Ghostty's
# injection doesn't reach the pane shells, so ours is what makes { / } work.
if [[ -z "$_OSC133_LOADED" && ( -n "$TMUX" || "$TERM_PROGRAM" != ghostty ) ]]; then
  _OSC133_LOADED=1
  autoload -Uz add-zsh-hook
  _osc133_precmd()  { print -Pn '\e]133;A\e\\'; }
  _osc133_preexec() { print -Pn '\e]133;C\e\\'; }
  add-zsh-hook precmd  _osc133_precmd
  add-zsh-hook preexec _osc133_preexec
fi
