# shell-integration.zsh — sourced from ~/.zshrc (wired up by scripts/install-deps.sh).
# Enables the CLI tooling this tmux (+ optional Ghostty) setup relies on. See CHEATSHEET.md.
# Everything here is plain zsh + tools already installed (fzf, zoxide, ripgrep):
# no plugins, nothing running in the background.

# Default editor for terminal tools (tmux `prefix E` capture-to-editor, git, …)
export EDITOR="${EDITOR:-vim}"

# History — oh-my-zsh already shares it across panes; on top of that keep
# only the latest copy of a repeated command, and save as much as we keep.
setopt HIST_IGNORE_ALL_DUPS
SAVEHIST=$HISTSIZE

# fzf — fuzzy finder.  Ctrl-R history · Ctrl-T files · Alt-C cd-into-dir
# Ctrl-T / Alt-C use fzf's own built-in file walker (no extra tools). Skip dirs
# that only add noise in PHP/JS projects. These are directory NAMES, skipped
# at any depth; fzf's defaults (.git, node_modules) are repeated because this
# list replaces them.
_tc_fzf_skip='--walker-skip=.git,node_modules,vendor,.idea'
export FZF_CTRL_T_OPTS="$_tc_fzf_skip"
export FZF_ALT_C_OPTS="$_tc_fzf_skip"
unset _tc_fzf_skip
command -v fzf >/dev/null && source <(fzf --zsh)

# zoxide — smart cd.  `z <part-of-path>` jumps · `zi` picks interactively
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"

autoload -Uz add-zsh-hook

# OSC 133 prompt marks — let tmux jump between command prompts (prefix [ then { / }).
# Skipped in a bare Ghostty shell: Ghostty injects its own OSC 133 there, and
# doubling the marks would confuse its jump_to_prompt. Inside tmux Ghostty's
# injection doesn't reach the pane shells, so ours is what makes { / } work.
if [[ -z "$_OSC133_LOADED" && ( -n "$TMUX" || "$TERM_PROGRAM" != ghostty ) ]]; then
  _OSC133_LOADED=1
  _osc133_precmd()  { print -Pn '\e]133;A\e\\'; }
  _osc133_preexec() { print -Pn '\e]133;C\e\\'; }
  add-zsh-hook precmd  _osc133_precmd
  add-zsh-hook preexec _osc133_preexec
fi

# ─── Notify when a long command finishes ──────────────────────────────
# macOS notification "✓ make up — 2m 14s" for commands that ran longer than
# TMUXCFG_NOTIFY_AFTER seconds (default 30). Interactive programs are skipped.
# Cost: two timestamps per command (zsh builtin); osascript only when it fires.
zmodload zsh/datetime
: ${TMUXCFG_NOTIFY_AFTER:=30}
typeset -ga TMUXCFG_NOTIFY_IGNORE=(vim nvim vi less more man top htop btop ssh tmux claude lazygit fzf watch tail)

_tc_notify_preexec() {
  _tc_cmd_start=$EPOCHREALTIME
  _tc_cmd=$1
}
_tc_notify_precmd() {
  local exit_code=$?
  [[ -n $_tc_cmd_start ]] || return 0
  local -i elapsed=$(( EPOCHREALTIME - _tc_cmd_start ))
  local cmd=$_tc_cmd
  unset _tc_cmd_start _tc_cmd
  (( elapsed >= TMUXCFG_NOTIFY_AFTER )) || return 0
  local first=${${(z)cmd}[1]}
  (( ${TMUXCFG_NOTIFY_IGNORE[(Ie)$first]} )) && return 0
  local took
  if (( elapsed >= 60 )); then took="$(( elapsed / 60 ))m $(( elapsed % 60 ))s"; else took="${elapsed}s"; fi
  local mark='✓'; (( exit_code )) && mark="✗ ($exit_code)"
  # Command text goes in as an argument, never spliced into AppleScript source.
  osascript -e 'on run argv' \
            -e 'display notification (item 1 of argv) with title (item 2 of argv)' \
            -e 'end run' \
            "${cmd[1,120]} — $took" "$mark Термінал" >/dev/null 2>&1 &!
}
add-zsh-hook preexec _tc_notify_preexec
add-zsh-hook precmd  _tc_notify_precmd

# ─── Command highlighting while typing ────────────────────────────────
# The command word turns green if it exists (binary, alias, function,
# builtin, directory for autocd) and red if it doesn't. Only the first word,
# not full syntax. The lookup result is cached until the word changes, so a
# keystroke elsewhere in the line costs nothing. Our entries carry
# memo=tc-hl, so zsh-autosuggestions' own highlight is left alone.
typeset -g _tc_hl_word='' _tc_hl_ok=0
_tc_hl() {
  emulate -L zsh
  region_highlight=( ${region_highlight:#*memo=tc-hl} )
  [[ $BUFFER =~ '^([[:space:]]*)([^[:space:];|&<>()]+)' ]] || return 0
  local pre=$match[1] word=$match[2]
  [[ $word == *=* ]] && return 0            # FOO=bar cmd — env assignment
  if [[ $word != $_tc_hl_word ]]; then
    _tc_hl_word=$word
    if whence -- "$word" >/dev/null 2>&1 || [[ -d ${~word} ]] 2>/dev/null; then
      _tc_hl_ok=1
    else
      _tc_hl_ok=0
    fi
  fi
  local style='fg=red'; (( _tc_hl_ok )) && style='fg=green'
  region_highlight+=( "${#pre} $(( ${#pre} + ${#word} )) $style memo=tc-hl" )
}
if [[ -o interactive ]]; then
  autoload -Uz add-zle-hook-widget
  add-zle-hook-widget line-pre-redraw _tc_hl
fi
