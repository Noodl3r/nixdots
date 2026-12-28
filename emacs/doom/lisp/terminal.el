;;; lisp/terminal.el --- Shells and vterm -*- lexical-binding: t; -*-

;; Keep internal shell commands POSIX; use fish only for interactive terminals.
(setq shell-file-name (or (executable-find "bash") shell-file-name)
      explicit-shell-file-name (or (executable-find "fish") explicit-shell-file-name))

;; Fixing vterm stuff
(after! vterm
  (setq vterm-shell (or (executable-find "fish") vterm-shell)
        vterm-min-window-width 20)
  (setq vterm-keymap-exceptions
        '("C-c" "C-x" "C-u" "C-g" "C-l")))
