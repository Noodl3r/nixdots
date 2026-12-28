;;; lisp/magit.el --- Git and Forge -*- lexical-binding: t; -*-

;; Magit stuff
(setq magit-prefer-remote-upstream t)
(setq forge-topic-list-limit '(30 . 6))
(use-package! forge
  :after magit)
(setq auth-sources '("~/.authinfo"))
