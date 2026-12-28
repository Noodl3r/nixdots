;;; lisp/editing.el --- Editing, Evil, windows, and session state -*- lexical-binding: t; -*-

(setq select-enable-clipboard t)
(setq select-enable-primary t)
(setq evil-want-fine-undo t)

;; Reloading changes from outside emacs.
(global-auto-revert-mode 1)

;; Don't block saves formatting very large files.
(defun +format--inhibit-large-buffers-h ()
  "Skip format-on-save in buffers larger than 500 KiB."
  (> (buffer-size) 500000))
(add-hook 'apheleia-inhibit-functions #'+format--inhibit-large-buffers-h)

;; cursor positons between sessions / other similar stuff
(save-place-mode 1)
(recentf-mode 1)
(savehist-mode 1)

;; Whitespace :
(add-hook 'before-save-hook #'delete-trailing-whitespace)

;; Window stuff.
(winner-mode 1)
(after! evil
  (setq evil-split-window-below t
        evil-vsplit-window-right t))

;; Thing for s/S
(after! evil-snipe
  (evil-define-key* '(normal motion) evil-snipe-mode-map
    "s" nil
    "S" nil))

(map! :leader "W" #'save-buffer)

;; Terminal-style paste from the system clipboard (works in the minibuffer too).
(map! :g "C-S-v" #'clipboard-yank)

;; Deleting windows
(map! :leader
      "w x" #'delete-window
      "w d" nil)

;; The arrow thing I enjoy (but let vterm receive up/down for shell history).
(defun +my/arrow-up ()
  "Send <up> to vterm, otherwise move up a visual line."
  (interactive)
  (if (and (derived-mode-p 'vterm-mode)
           (not (bound-and-true-p vterm-copy-mode)))
      (vterm-send-key "<up>")
    (evil-previous-visual-line)))

(defun +my/arrow-down ()
  "Send <down> to vterm, otherwise move down a visual line."
  (interactive)
  (if (and (derived-mode-p 'vterm-mode)
           (not (bound-and-true-p vterm-copy-mode)))
      (vterm-send-key "<down>")
    (evil-next-visual-line)))

(map! :nvi "<down>" #'+my/arrow-down
      :nvi "<up>"   #'+my/arrow-up)
(map! :ni "C-l"  #'spell-fu-goto-previous-error)

;; Getting emacs to just close
(setq confirm-kill-emacs nil)
