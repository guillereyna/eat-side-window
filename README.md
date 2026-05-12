# eat-side-window

Project-aware side-window terminal sessions for [eat](https://codeberg.org/akib/emacs-eat).

Opens a shell in a right-side window scoped to the current project root. Provides ergonomic char-mode bindings for window management without leaving the terminal.

## Requirements

- Emacs 28.1+
- [eat](https://codeberg.org/akib/emacs-eat) 0.9+

## Installation

### Manual

Clone this repo and add it to your load path:

```elisp
(add-to-list 'load-path "/path/to/eat-side-window")
(require 'eat-side-window)
```

### use-package

```elisp
(use-package eat-side-window
  :load-path "/path/to/eat-side-window"
  :commands (eat-side-window-shell eat-side-window-open)
  :bind ("C-c t" . eat-side-window-shell)
  :config
  ;; optional: use projectile for root detection
  (with-eval-after-load 'projectile
    (setq eat-side-window-root-function #'projectile-project-root)))
```

## Usage

Call `eat-side-window-shell` (or bind it) to open a shell in a side window at your project root. Calling it again while the session exists brings the existing buffer back into focus rather than opening a new one.


## Keybindings

These are active in char-mode inside eat-side-window buffers:

| Key             | Action                                          |
|-----------------|-------------------------------------------------|
| `C-M-k`         | Kill the terminal buffer (and window if split)  |
| `C-M-0`         | Delete the terminal window                      |
| `C-M-1`         | Pop terminal out of side window and maximize    |
| `C-M-y`         | Yank into the terminal                          |
| `C-M-w`         | Copy from the terminal                          |
| `M-S-<left/right/up/down>` | Move between windows                |

## Customization

| Variable                        | Default                          | Description                              |
|---------------------------------|----------------------------------|------------------------------------------|
| `eat-side-window-root-function` | `project-current` / `project-root` | Function returning the project root    |
| `eat-side-window-width`         | `0.5`                            | Side window width as fraction of frame   |
| `eat-side-window-shell-program` | `$ESHELL` or `shell-file-name`   | Shell to run                             |

### Using projectile as the root finder

```elisp
(with-eval-after-load 'projectile
  (setq eat-side-window-root-function #'projectile-project-root))
```

### Opening other session types

`eat-side-window-open` is the generic entry point if you want sessions beyond a plain shell.  The first argument is a label used in the buffer name; the second is the program to run.  Calling the command again while the session is alive brings the existing buffer back rather than opening a new one.

```elisp
(defun my-python-repl ()
  (interactive)
  (eat-side-window-open "python" "python3"))

(keymap-global-set "C-c r" #'my-python-repl)
```

A common pattern is pinning a long-running CLI tool the same way.  For example, opening [Claude Code](https://claude.ai/code) in a persistent side window:

```elisp
(defun my-claude-session ()
  "Open a Claude Code session in a side window."
  (interactive)
  (eat-side-window-open "claude" "claude"))

(keymap-global-set "C-c o" #'my-claude-session)
```

## License

MIT
