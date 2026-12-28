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
        vterm-min-window-width 20
        vterm-keymap-exceptions
        '("C-c" "C-x" "C-u" "C-g" "C-l")))

;; Pi coding agent via Pilish: native Emacs chat/input buffers, one session per
;; project directory, Markdown rendering, Evil integration, and `pilish-toggle'.
;; The package is declared in doom/packages.el.
;; Size the input pane to its draft: starts at one line and grows to four.
(after! pilish
  (setq pilish-input-window-height 'fit
        pilish-input-window-max-height 4))

(defvar +pi--pane-parameter '+pi-pane
  "Window parameter marking windows created for the Pilish side split.")

(defun +pi--session-buffers ()
  "Return (CHAT . INPUT) for the current project's Pilish session, or nil."
  (let ((chat-buf (if (derived-mode-p 'pilish-chat-mode 'pilish-input-mode)
                       (pilish--get-chat-buffer)
                     (car (pilish-project-buffers)))))
    (when (buffer-live-p chat-buf)
      (cons chat-buf
            (buffer-local-value 'pilish--input-buffer chat-buf)))))

(defun +pi--session-visible-p (chat-buf input-buf)
  "Return non-nil when CHAT-BUF or INPUT-BUF is visible in the selected frame."
  (or (get-buffer-window-list chat-buf nil)
      (and (buffer-live-p input-buf)
           (get-buffer-window-list input-buf nil))))

(defun +pi--display-in-side-split (chat-buf input-buf)
  "Show CHAT-BUF and INPUT-BUF in a half-width pane right of the current window.
The current window keeps its buffer and the left half of its width; Pilish
splits the new right pane between chat and input as usual."
  (let ((base (selected-window))
        (min-width (if (boundp 'window-min-width)
                        (symbol-value 'window-min-width)
                      10)))
    ;; Each half must be wide enough for Pilish to split into chat + input.
    (if (>= (window-total-width base)
            (* 2 min-width))
        (let ((pane (split-window-right
                      (max min-width
                           (floor (window-total-width base) 2)))))
          (select-window pane)
          (condition-case err
              (progn
                (pilish--display-buffers chat-buf input-buf)
                (dolist (win (append
                               (get-buffer-window-list chat-buf nil)
                               (and (buffer-live-p input-buf)
                                    (get-buffer-window-list input-buf nil))))
                  (when (window-live-p win)
                    (set-window-parameter win +pi--pane-parameter t))))
            (error
             (when (window-live-p pane)
               (delete-window pane))
             (signal (car err) (cdr err)))))
      (pilish--display-buffers chat-buf input-buf))))

(defun +pi--hide-session (chat-buf input-buf)
  "Hide CHAT-BUF and INPUT-BUF, removing the side-split pane when we made it."
  (dolist (buf (delq nil (list input-buf chat-buf)))
    (when (buffer-live-p buf)
      (dolist (win (get-buffer-window-list buf nil))
        (when (and (window-live-p win)
                   (window-parameter win +pi--pane-parameter))
          (if (eq (window-deletable-p win) t)
              (delete-window win)
            (with-selected-window win
              (bury-buffer)))))))
  ;; Fall back to Pilish's own hide for windows we did not create.
  (when (and (buffer-live-p chat-buf)
             (+pi--session-visible-p chat-buf input-buf))
    (with-current-buffer chat-buf
      (pilish--hide-session-windows))))

(defun +pi/toggle ()
  "Start the current project's Pilish session, or toggle its windows.
Pilish is shown in a half-width pane right of the current window rather than
taking over the frame."
  (interactive)
  (require 'pilish)
  (let* ((session (+pi--session-buffers))
         (chat-buf (car session))
         (input-buf (cdr session)))
    (cond
     ((null chat-buf)
      (let* ((dir (pilish--session-directory))
             (chat-buf (pilish--setup-session dir nil))
             (input-buf (buffer-local-value 'pilish--input-buffer chat-buf)))
        (+pi--display-in-side-split chat-buf input-buf)))
     ((+pi--session-visible-p chat-buf input-buf)
      (+pi--hide-session chat-buf input-buf))
     (t
      (+pi--display-in-side-split chat-buf input-buf)))))

(map! :leader
      :desc "pi coding agent (toggle)" "o i" #'+pi/toggle)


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
