(setq doom-font
      (font-spec :family "Iosevka Comfy" :size 24 :weight 'medium)
      doom-symbol-font (font-spec :family "Symbols Nerd Font Mono" :size 24))

;; Keep internal shell commands POSIX; use fish only for interactive terminals.
(setq shell-file-name (or (executable-find "bash") shell-file-name)
      explicit-shell-file-name (or (executable-find "fish") explicit-shell-file-name))

;; Setup stuff
(require 'server)
(unless (server-running-p)
  (server-start))


;; Potential themes : modus-vivendi, ir-black, haki, manoj-dark, vulkanite-aether, vulkanite-vantablack, vulkanite wave,
(setq doom-theme 'vulkanite-aether)


(setq select-enable-clipboard t)
(setq select-enable-primary t)
(setq evil-want-fine-undo t)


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

;; Reloading changes from outside emacs.
(global-auto-revert-mode 1)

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

;; Don't block saves formatting very large files.
(defun +format--inhibit-large-buffers-h ()
  "Skip format-on-save in buffers larger than 500 KiB."
  (> (buffer-size) 500000))
(add-hook 'apheleia-inhibit-functions #'+format--inhibit-large-buffers-h)

;; cursor positons between sessions / other similar stuff
(save-place-mode 1)
(recentf-mode 1)
(savehist-mode 1)
(setq scroll-margin 6
      scroll-conservatively 101
      scroll-preserve-screen-position t)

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
;; resizing
(setq resize-mini-windows nil)
;; The arrow thing I enjoy
(map! :nvi "<down>" #'evil-next-visual-line
      :nvi "<up>"   #'evil-previous-visual-line)
(map! :ni "C-l"  #'spell-fu-goto-previous-error)

;; Patching for gcc etc.
(after! eglot
  (setq eglot-send-changes-idle-time 0.5)

  (add-to-list 'eglot-server-programs
               '((c-mode c-ts-mode c++-mode c++-ts-mode)
                 . ("clangd"
                    "--background-index"
                    "--query-driver=/nix/store/*-gcc-wrapper-*/bin/gcc,/nix/store/*-gcc-wrapper-*/bin/g++,/nix/store/*-clang-wrapper-*/bin/clang,/nix/store/*-clang-wrapper-*/bin/clang++"))))

;; Patching for java stupidity
(after! eglot
  (add-to-list 'eglot-server-programs
               '((java-mode java-ts-mode) . ("jdtls")))

  (add-hook 'java-mode-hook #'eglot-ensure)
  (add-hook 'java-ts-mode-hook #'eglot-ensure))

;; Typst: syntax coloring (tree-sitter), no LSP. typstyle handles
;; (format +onsave) via apheleia.
;; Live preview: `typst watch' runs in a compilation buffer (doom pops it
;; up at the bottom, errors stay visible, `g' restarts it) and the pdf
;; opens in a right split where auto-revert refreshes it on each rebuild.
(use-package! typst-ts-mode
  :mode "\\.typ\\'")

(defun +typst--file (&optional file)
  "FILE, or the current buffer's .typ file, or ask."
  (or file
      (and buffer-file-name (string-suffix-p ".typ" buffer-file-name)
           buffer-file-name)
      (read-file-name "Typst file: " nil nil t nil
                      (lambda (f) (or (file-directory-p f)
                                      (string-suffix-p ".typ" f))))))

(defun +typst/watch (&optional file)
  "Start (or restart) `typst watch' on FILE (default: current .typ file).
Runs in the file's own directory, so imports relative to it resolve."
  (interactive)
  (let* ((file (+typst--file file))
         (default-directory (file-name-directory file))
         (buf-name (format "*typst watch: %s*" (file-name-nondirectory file)))
         (compilation-buffer-name-function (lambda (_) buf-name)))
    (when-let* ((buf (get-buffer buf-name)))
      (when-let* ((proc (get-buffer-process buf)))
        (delete-process proc))
      (kill-buffer buf))
    (compilation-start (format "typst watch %s" (shell-quote-argument file)))))

(defun +typst/preview (&optional file)
  "Run `+typst/watch' on FILE and open its pdf in a right-side split."
  (interactive)
  (let* ((file (+typst--file file))
         (pdf (concat (file-name-sans-extension file) ".pdf")))
    ;; one synchronous compile so the pdf exists right away
    (unless (file-exists-p pdf)
      (call-process "typst" nil nil nil "compile" file pdf))
    (+typst/watch file)
    (if (file-exists-p pdf)
        (display-buffer (find-file-noselect pdf)
                        '(display-buffer-in-side-window . ((side . right)
                                                           (window-width . 0.5))))
      (message "+typst: no pdf yet -- check the watch buffer for errors"))))

(map! :leader
      :desc "typst watch + pdf split" "o h" #'+typst/preview)
(map! :after typst-ts-mode
      :map typst-ts-mode-map
      :localleader
      :desc "typst watch"       "c" #'+typst/watch
      :desc "pdf split preview" "r" #'+typst/preview)

(use-package! typst-overlay
  :hook (org-mode . typst-overlay-mode)
  :custom
  (typst-overlay-scale 1.0)
  (typst-overlay-idle-refresh-delay 0.25))

;; Lsp speed up thing
(setq read-process-output-max (* 1024 1024))

;; Company config
(after! company
  (setq company-idle-delay 0.3
        company-minimum-prefix-length 2
        company-tooltip-limit 5
        company-selection-wrap-around t))


;; Projectile
(after! projectile
  (setq projectile-enable-caching t
        projectile-switch-project-action #'projectile-dired
        projectile-project-root-files-bottom-up '(".git")
        projectile-project-root-files nil
        projectile-project-root-files-top-down-recurring nil
        projectile-project-root-functions '(projectile-root-local projectile-root-bottom-up)
        projectile-warn-on-prefixless-dirconfig-lines nil))

;; pdf-tools
(after! pdf-tools
  (add-hook 'pdf-view-mode-hook #'auto-revert-mode)
  (add-hook 'pdf-view-mode-hook #'pdf-view-roll-minor-mode)
  (map! :map pdf-view-mode-map
        :n "J" #'pdf-view-next-page-command
        :n "K" #'pdf-view-previous-page-command))
(map! :map pdf-view-mode-map
      "C-S-c" #'pdf-view-kill-ring-save)

;; Compilation stuff
(setq compilation-scroll-output 'first-error)
(setq compilation-ask-about-save nil)
(defun +my/compile-project-root-a (orig-fn command &optional comint)
  (let ((default-directory
         (or (projectile-project-root)
             default-directory)))
    (funcall orig-fn command comint)))

(advice-add 'compile :around #'+my/compile-project-root-a)

;; Getting emacs to just close
(setq confirm-kill-emacs nil)

;; Magit stuff
(setq magit-prefer-remote-upstream t)
(setq forge-topic-list-limit '(30 . 6))
(use-package! forge
  :after magit)
(setq auth-sources '("~/.authinfo"))

;; Fixing vterm stuff
(after! vterm
  (setq vterm-shell (or (executable-find "fish") vterm-shell)
        vterm-keymap-exceptions
        '("C-c" "C-x" "C-u" "C-g" "C-l")))

;; Pi coding agent in a project-root vterm.
(defun +pi--display-buffer (buf)
  "Show BUF in a clean, equal-width vertical split on the right."
  (let ((win (get-buffer-window buf)))
    (unless win
      (delete-other-windows)
      (setq win (split-window-right))
      (set-window-buffer win buf)
      (balance-windows))
    (select-window win)))

(defun +pi/open (&optional arg)
  "Open or create a pi session in a vterm at the project root.
With prefix ARG, start a fresh session."
  (interactive "P")
  (require 'vterm)
  (let* ((root (or (doom-project-root) default-directory))
         (pi (or (executable-find "pi") "pi"))
         (command (if (executable-find "direnv")
                       (format "direnv exec . %s" (shell-quote-argument pi))
                     (shell-quote-argument pi)))
         (buf (and (not arg) (get-buffer "*pi*"))))
    (unless (and buf (vterm-check-proc buf))
      (when buf (kill-buffer buf))
      (setq buf (generate-new-buffer "*pi*"))
      (with-current-buffer buf
        (setq default-directory root)
        (let ((old-vterm-shell vterm-shell))
          (setq vterm-shell command)
          (unwind-protect
              (vterm-mode)
            (setq vterm-shell old-vterm-shell)))))
    (+pi--display-buffer buf)))

(map! :leader
      :desc "pi coding agent" "o i" #'+pi/open)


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
