# Terminal cheat sheet

Quick reference for the productivity features added on top of plain tmux + Ghostty.
tmux prefix is **`Ctrl+a`**.

> Install / re-install everything: `./install.sh` (or just the extras:
> `scripts/install-deps.sh`). Both are idempotent.

---

## 1. Project sessionizer (fzf) — the big one

Fuzzy-jump to any of your `~/PhpstormProjects` projects, each in its own tmux
session. Creates the session if it doesn't exist, switches to it if it does.

| Key | Where | What |
|-----|-------|------|
| `Ctrl+a` then `f` | tmux | Open the project picker in a popup |
| `Cmd+o`           | Ghostty | Same picker (sends `prefix f`) |
| `tmux-sessionizer` | shell | Run from the command line |
| `tmux-sessionizer ~/path` | shell | Jump straight to a session for a path |

Inside the picker: type to filter, `Enter` to open, `Esc` to cancel.
Add more project roots by editing `SEARCH_ROOTS` in `tmux/bin/tmux-sessionizer`.

---

## 2. zoxide — smart `cd`

Learns the directories you visit most, so you jump with a fragment of the name.

| Command | What |
|---------|------|
| `z tmux`  | cd to the best match for "tmux" (e.g. `~/PhpstormProjects/tmux-config`) |
| `z proj api` | match on multiple fragments |
| `zi`      | interactive pick (via fzf) |

The more you use it, the better it ranks. Plain `cd` still works as always.

---

## 3. fzf key bindings (shell)

Installed with fzf's zsh integration:

| Key | What |
|-----|------|
| `Ctrl+r` | Fuzzy-search command history |
| `Ctrl+t` | Fuzzy-pick a file/path, insert it into the command line |
| `Alt+c`  | Fuzzy-pick a subdirectory and `cd` into it |

---

## 4. Prompt navigation (jump between commands)

Powered by OSC 133 prompt marks emitted by the shell.

| Key | Where | What |
|-----|-------|------|
| `{` / `}` | tmux copy-mode | Jump to previous / next prompt |
| `Cmd+↑` / `Cmd+↓` | Ghostty, **outside** tmux | Same, using Ghostty's own marks |

Enter copy-mode with `Ctrl+a [`, then use `{` / `}`. Inside tmux Ghostty's
`Cmd+↑/↓` can't work (tmux owns the screen) — use copy-mode.

---

## 5. tmux quality-of-life

| Key (after `Ctrl+a`) | What |
|----------------------|------|
| `e`     | Toggle **sync mode** — type into all panes at once (shows ON/OFF) |
| `C-l`   | Clear screen **and** scrollback history |
| `E`     | Dump the current pane's scrollback into `$EDITOR` (new window) |
| `?`     | Help popup: every key of this setup in two columns (raw tmux list: `Ctrl+a : list-keys`) |
| `t`     | Theme picker (fzf + colour preview; `Ctrl+a` inside shows all 800+ themes). Also `tmux-theme "Name"` from a shell |

(`Ctrl+l` alone is pane-navigation "move right", hence `prefix C-l` for clear.)

| Key (after `Ctrl+a`) | What |
|----------------------|------|
| `` ` `` | Scratch shell in a floating popup (current folder; `exit` closes) |
| `F` | Pick a URL / path / git hash / IP from the screen → clipboard |
| `G` | Git branches via fzf, newest first → `git switch` |
| `P` | Toggle logging this pane's output as plain text to `tmux-<session>-w<N>p<N>-<time>.log` in the pane's current folder (`● REC` in the border; ignored by git via `.git/info/exclude`) |

Tabs are named after the current folder (your own `Ctrl+a ,` name sticks).
A background tab that printed something turns yellow with `●` until you open it.

## 5b. Shell extras (plain zsh, no plugins)

- **Command highlighting** — first word green if it exists, red if not.
- **Long-command notification** — macOS notification after anything that ran
  longer than 30 s (`TMUXCFG_NOTIFY_AFTER=60` to change; skip a program with
  `TMUXCFG_NOTIFY_IGNORE+=(name)`).
- **Quieter `Ctrl+t` / `Alt+c`** — fzf's built-in walker skips `.git`,
  `node_modules`, `vendor`, `.idea`.

---

## 6. Ghostty → tmux (tmux mode, `ghostty/tmux.ghostty`)

Every Ghostty window attaches to tmux session `main` (created if missing).
Closing a window only **detaches**. Ghostty's own tabs/splits are replaced by
Cmd-shortcuts that send the tmux prefix:

| Ghostty | Sends | What |
|---------|-------|------|
| `Cmd+t` | `prefix c` | New tmux window |
| `Cmd+w` | `prefix x` | Close current pane (tmux asks y/n; last pane closes the window) |
| `Cmd+Shift+w` | — | Close the Ghostty window itself (= detach) |
| `Cmd+d` / `Cmd+Shift+d` | `prefix \|` / `prefix -` | Split right / down |
| `Cmd+1…9` | `prefix 1…9` | Go to window N |
| `Cmd+Shift+[` / `]` | `prefix p` / `n` | Previous / next window |
| `Cmd+o` | `prefix f` | Project picker |
| `Cmd+k` | `prefix C-l` | Clear screen + scrollback |
| `Cmd+←` | `Ctrl+a Ctrl+a` | Line start (Ghostty's default sent a bare `Ctrl+a` = the prefix) |
| Left `Option` | Alt | So `Alt+c` (fzf) works on the Ukrainian layout too |

Turn tmux mode off: comment out `config-file = ?tmux.ghostty` in
`ghostty/config.ghostty`, then `Cmd+Shift+,`.

---

## What lives where

| Thing | File |
|-------|------|
| tmux keybindings & options | `tmux/tmux.conf` |
| Popup scripts (sessionizer, grab, git-branch) | `tmux/bin/` |
| Git diff/merge settings (included from `~/.gitconfig`) | `git/gitconfig` |
| Session presets | `tmux/presets/` |
| Ghostty look & behaviour | `ghostty/config.ghostty` |
| Custom Ghostty themes (UML Dark) | `ghostty/themes/` |
| Current theme choice (local, git-ignored) | `ghostty/theme.ghostty` |
| Ghostty tmux mode | `ghostty/tmux.ghostty` |
| Shell integration (fzf, zoxide, OSC 133, `$EDITOR`) | `shell/shell-integration.zsh` |
| Dependency installer | `scripts/install-deps.sh` |

`~/.zshrc` just sources `shell/shell-integration.zsh` between the
`# >>> tmux-config shell integration >>>` markers — edit the repo file, not zshrc.
