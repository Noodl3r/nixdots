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

(defun +my/spell-fu--suggestions (word)
  "Return spelling suggestions for WORD, or nil if none are available."
  (require 'ispell)
  (ispell-set-spellchecker-params)
  (ispell-accept-buffer-local-defs)
  (unless (process-live-p ispell-process)
    (ispell-init-process))
  ;; Reset any stale output from earlier lookups before running WORD.
  (let ((ispell-filter nil)
        (ispell-filter-continue nil))
    (let ((poss (ispell--run-on-word word)))
      (when (listp poss)
        (append (nth 2 poss) (nth 3 poss))))))

(defun +my/spell-fu-autocorrect-previous-error ()
  "Jump to the previous spelling error, autocorrect it, and return point."
  (interactive)
  (let ((origin (point-marker)))
    (unwind-protect
        (when (spell-fu-goto-previous-error)
          (let* ((start (point))
                 (word (spell-fu--word-at-point))
                 (end (and word (+ start (length word))))
                 (suggestions (and word (+my/spell-fu--suggestions word)))
                 (replacement (car suggestions)))
            (cond
             ((null word)
              (message "Spell-fu: no word at point"))
             ((null suggestions)
              (message "No spelling suggestions for %S" word))
             ((string= replacement word)
              (message "No correction found for %S" word))
             (t
              (goto-char start)
              (delete-region start end)
              (insert replacement)
              (message "Corrected %s -> %s" word replacement)))))
      (goto-char origin)
      (set-marker origin nil))))

(map! :ni "C-l"  #'+my/spell-fu-autocorrect-previous-error)

;; Getting emacs to just close
(setq confirm-kill-emacs nil)
