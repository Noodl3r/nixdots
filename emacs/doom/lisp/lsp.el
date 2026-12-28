;;; lsp.el --- Eglot, language servers, and completion -*- lexical-binding: t; -*-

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

;; Lsp speed up thing
(setq read-process-output-max (* 1024 1024))

;; Company config
(after! company
  (setq company-idle-delay 0.3
        company-minimum-prefix-length 2
        company-tooltip-limit 5
        company-selection-wrap-around t))
