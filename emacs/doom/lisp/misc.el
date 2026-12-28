;;; lisp/misc.el --- Server and other odds and ends -*- lexical-binding: t; -*-

;; Setup stuff
(require 'server)
(unless (server-running-p)
  (server-start))
