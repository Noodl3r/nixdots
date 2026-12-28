;;; lisp/ui.el --- Appearance, fonts, modeline, and visual tweaks -*- lexical-binding: t; -*-

(setq doom-font
      (font-spec :family "Iosevka Comfy" :size 24 :weight 'medium)
      doom-symbol-font (font-spec :family "Symbols Nerd Font Mono" :size 24))

;; Potential themes : modus-vivendi, ir-black, haki, manoj-dark, vulkanite-aether, vulkanite-vantablack, vulkanite wave,
(setq doom-theme 'ef-dark)

;; Line numbers :
(setq display-line-numbers-type 'relative)
;; I hate the indicator at the bottom
(setq-default indicate-empty-lines nil)

;; Whitespace :
(setq whitespace-style '(face indentation trailing lines-tail))
;; (global-whitespace-mode t) slow?

;; Removing stupid splash on start up:
;; (remove-hook '+dashboard-functions #'+dashboard-widget-banner)
;; Maybe silly photo instead of removal...
(setq fancy-splash-image (expand-file-name "logo.png" doom-private-dir))

;; Turning off the highlighting of the line via fighting with
(global-hl-line-mode -1)
(setq hl-line-mode nil)
(add-hook 'after-change-major-mode-hook
          (lambda () (hl-line-mode -1)))
(remove-hook 'doom-first-buffer-hook #'global-hl-line-mode)
(remove-hook 'after-change-major-mode-hook
             #'global-hl-line-mode-enable-in-buffer)

;; I like line wrapping :(
(add-hook 'text-mode-hook #'visual-line-mode)
(add-hook 'prog-mode-hook #'visual-line-mode)
(add-hook 'lisp-interaction-mode-hook #'visual-line-mode)

;; Scrolling and minibuffer sizing.
(setq scroll-margin 6
      scroll-conservatively 101
      scroll-preserve-screen-position t
      resize-mini-windows nil)

;; Mode line config
(after! doom-modeline
  (setq
   doom-modeline-height 16
   doom-modeline-vcs-icon t
   doom-modeline-vcs-max-length 35
   doom-modeline-modal nil
   doom-modeline-buffer-encoding nil
   doom-modeline-enable-buffer-position nil
   doom-modeline-enable-word-count nil
   doom-modeline-check t
   doom-modeline-lsp t))
(remove-hook 'doom-modeline-mode-hook #'size-indication-mode)

;; Rainbow!
(defun +rainbow-delimiters-maybe-h ()
  "Enable rainbow-delimiters only in buffers under 200 KiB."
  (when (< (buffer-size) 200000)
    (rainbow-delimiters-mode 1)))

(use-package! rainbow-delimiters
  :hook (prog-mode . +rainbow-delimiters-maybe-h))
