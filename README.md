# tmux-config

Термінальний сетап: **tmux — основа**, [Ghostty](https://ghostty.org) — опційний фронтенд над ним.
tmux тримає сесії, вікна, панелі й відновлення, тож сетап однаково працює в будь-якому терміналі (Ghostty, Terminal.app, ssh).
Ghostty лише рендерить tmux і додає Mac-шорткати (`Cmd+t`, `Cmd+d`, `Cmd+1…9`), які керують tmux.

Префікс tmux — `Ctrl+a` (як у screen; не конфліктує з macOS Ctrl+Space). tmux не має власних hex-кольорів — бере палітру терміналу, тож підлаштовується під будь-яку тему Ghostty (за замовчуванням GitHub Dark Default ≈ Lake з Story Tail).

## Структура

```
tmux/
  tmux.conf              конфіг tmux (→ ~/.tmux.conf)
  bin/                   скрипти для попапів (усі → ~/.local/bin)
    tmux-sessionizer     fzf-вибір проєкту → окрема сесія
    tmux-grab            URL / шлях / git-хеш / IP з екрана → буфер обміну
    tmux-git-branch      fzf по гілках (найсвіжіші зверху) → git switch
    tmux-pane-log        запис виводу панелі в її поточну папку (чистий текст)
  presets/               bash-скрипти, що піднімають готові сесії
ghostty/                 вся тека → ~/.config/ghostty
  config.ghostty         вигляд і поведінка Ghostty
  tmux.ghostty           tmux-режим: автоattach до сесії main + Cmd-шорткати
shell/
  shell-integration.zsh  fzf, zoxide, OSC 133, сповіщення, підсвічування команд (з ~/.zshrc)
git/
  gitconfig              читабельніші diff/merge (підключається в ~/.gitconfig через include)
scripts/
  install-deps.sh        fzf, zoxide, блок у ~/.zshrc, симлінки tmux/bin, git include
install.sh / uninstall.sh
```

## Встановлення

```bash
git clone <repo> ~/PhpstormProjects/tmux-config
cd ~/PhpstormProjects/tmux-config
./install.sh               # або ./install.sh --no-ghostty
```

Скрипт ідемпотентний, усе, що заважає, бекапить у `*.bak.<дата>`:
1. Симлінкує `tmux/tmux.conf` → `~/.tmux.conf`.
2. Клонує/оновлює TPM у `~/.tmux/plugins/tpm`.
3. Ставить fzf і zoxide, прописує `shell/shell-integration.zsh` у `~/.zshrc`, кладе скрипти з `tmux/bin/` у `~/.local/bin`, додає `[include]` на `git/gitconfig` у `~/.gitconfig` (ваш власний вміст не змінюється).
4. Якщо встановлено Ghostty — симлінкує теку `ghostty/` → `~/.config/ghostty` і відсуває вбік шаблонний `~/Library/Application Support/com.mitchellh.ghostty/config.ghostty`, щоб конфіг був один.
5. Релоудить запущений tmux-сервер.

Далі: `tmux` (або просто відкрий Ghostty), **`Ctrl+a`** потім **`Shift+I`** — TPM скачає плагіни.

## Ghostty без tmux

Закоментуй рядок `config-file = ?tmux.ghostty` у `ghostty/config.ghostty` і зроби reload (`Cmd+Shift+,`). Лишиться тільки вигляд; вкладки й спліти знову будуть Ghostty-шні.

## Видалення

```bash
./uninstall.sh   # знімає симлінки; ~/.tmux/, блок у ~/.zshrc і бекапи лишає
```

## Плагіни tmux (через TPM)

Мінімум стороннього коду — лише те, що не замінити вбудованим:

- `tmux-resurrect` + `tmux-continuum` — auto-save/restore сесій між ребутами (збереження: `~/.local/share/tmux/resurrect`)

`tmux-sensible`, `tmux-yank` і `tmux-fzf` прибрано: їхні корисні налаштування прописані прямо в `tmux/tmux.conf`. Щоб видалити їхні теки з диска: `Ctrl+a` потім `Alt+u` (TPM clean).

## Ключові hotkey

| tmux | Ghostty | Дія |
|---|---|---|
| `Ctrl+a f` | `Cmd+o` | вибір проєкту (sessionizer) |
| `Ctrl+a c` | `Cmd+t` | нове вікно tmux |
| `Ctrl+a x` | `Cmd+w` | закрити панель (питає y/n; остання панель закриває вікно) |
| `Ctrl+a &` | | закрити вікно tmux з усіма панелями (питає y/n) |
| `Ctrl+a \` (або `\|`) | `Cmd+d` | split праворуч |
| `Ctrl+a -` | `Cmd+Shift+d` | split горизонтально |
| `Ctrl+a 1…9` | `Cmd+1…9` | перейти у вікно |
| `Ctrl+a p / n` | `Cmd+Shift+[ / ]` | попереднє / наступне вікно |
| `Ctrl+a a` | | останнє вікно, де був |
| `` Ctrl+a ` `` | | швидкий шел у спливаючому вікні (`exit` закриває) |
| `Ctrl+a F` | | вибрати URL / шлях / git-хеш / IP з екрана → у буфер обміну |
| `Ctrl+a G` | | git-гілки через fzf (найсвіжіші зверху) → переключитись |
| `Ctrl+a P` | | увімкнути / вимкнути запис виводу панелі у файл `tmux-<сесія>-w<N>p<N>-<час>.log` у поточній папці панелі (на рамці `● REC`; git його ігнорує через `.git/info/exclude`) |

Вкладки tmux називаються за поточною папкою (`api-baz`, `tmux-config`), а не `zsh`; власну назву через `Ctrl+a ,` tmux не перезаписує. Якщо у фоновому вікні з'явився вивід, його вкладка стає жовтою з `●` — до моменту, поки ви її не відкриєте.
| | `` Ctrl+` `` (з будь-якої програми) | quick terminal — виїжджає зверху |
| `Ctrl+a C-l` | `Cmd+k` | очистити екран і scrollback |
| `Ctrl+a h/j/k/l` | | навігація між pane (vim) |
| `Ctrl+a H/J/K/L` | | resize pane |
| `Ctrl+a r` | | reload конфіга |
| `Ctrl+a d` | `Cmd+Shift+w` | detach / закрити вікно Ghostty (сесія живе) |
| `Ctrl+a Ctrl+s / Ctrl+r` | | manual save / restore (resurrect) |

## Shell і git (без плагінів, лише zsh / fzf / git)

- **Підсвічування команди під час набору** — перше слово зелене, якщо команда існує, і червоне, якщо ні.
- **Сповіщення macOS про довгі команди** — після команд, що йшли довше 30 с: «✓ make up — 2m 14s» або «✗ (1) …». Поріг: `TMUXCFG_NOTIFY_AFTER=60`; виключення: `TMUXCFG_NOTIFY_IGNORE+=(команда)`. Інтерактивні програми (vim, ssh, less, …) пропускаються.
- **`Ctrl+T` / `Alt+C` без шуму** — вбудований обхід fzf пропускає `.git`, `node_modules`, `vendor`, `.idea`.
- **git** (`git/gitconfig`) — diff з алгоритмом `histogram`, переміщені рядки окремим кольором, префікси `i/ w/ c/`, конфлікти у стилі `zdiff3` (зі спільним предком).

Більше — у [CHEATSHEET.md](CHEATSHEET.md) і [GUIDE.md](GUIDE.md).
