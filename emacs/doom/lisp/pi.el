;;; lisp/pi.el --- Pi coding agent via Pilish -*- lexical-binding: t; -*-

;; Pi coding agent via Pilish: native Emacs chat/input buffers, one session per
;; project directory, Markdown rendering, Evil integration, and `pilish-toggle'.
;; The package is declared in doom/packages.el.

;; Pi-managed binaries and the treg CLI live in ~/.pi/agent/bin; make them
;; visible to Pilish sessions and Emacs shell commands too.
(let ((pi-bin (expand-file-name "~/.pi/agent/bin")))
  (when (file-directory-p pi-bin)
    (add-to-list 'exec-path pi-bin)
    (let ((path (getenv "PATH")))
      (unless (member pi-bin (split-string path ":"))
        (setenv "PATH" (concat pi-bin ":" path))))))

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
