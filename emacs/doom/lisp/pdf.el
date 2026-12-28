;;; lisp/pdf.el --- PDF viewing -*- lexical-binding: t; -*-

;; pdf-tools
(after! pdf-tools
  (add-hook 'pdf-view-mode-hook #'auto-revert-mode)
  (add-hook 'pdf-view-mode-hook #'pdf-view-roll-minor-mode)
  (map! :map pdf-view-mode-map
        :n "J" #'pdf-view-next-page-command
        :n "K" #'pdf-view-previous-page-command))
(map! :map pdf-view-mode-map
      "C-S-c" #'pdf-view-kill-ring-save)
