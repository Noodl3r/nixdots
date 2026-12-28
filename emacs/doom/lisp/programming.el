;;; lisp/programming.el --- Projects, compilation, and CMake -*- lexical-binding: t; -*-

;; Projectile
(after! projectile
  (setq projectile-enable-caching t
        projectile-switch-project-action #'projectile-dired
        projectile-project-root-files-bottom-up '(".git")
        projectile-project-root-files nil
        projectile-project-root-files-top-down-recurring nil
        projectile-project-root-functions '(projectile-root-local projectile-root-bottom-up)
        projectile-warn-on-prefixless-dirconfig-lines nil))

;; Compilation stuff
(setq compilation-scroll-output 'first-error)
(setq compilation-ask-about-save nil)
(defun +my/compile-project-root-a (orig-fn command &optional comint)
  (let ((default-directory
         (or (projectile-project-root)
             default-directory)))
    (funcall orig-fn command comint)))

(advice-add 'compile :around #'+my/compile-project-root-a)

;; C/C++ projects with a CMakeLists.txt: `compile' configures, builds and runs
;; the executable.  `g' in the compilation buffer re-runs the same command;
;; `C-u M-x compile' still lets you type a different one.
(defun +my/cmake-executable-name (root)
  "Guess the executable target for the CMake project at ROOT.
Use the first `add_executable' in ROOT/CMakeLists.txt, falling back to the
project directory name."
  (or (let ((cmakelists (expand-file-name "CMakeLists.txt" root)))
        (when (file-readable-p cmakelists)
          (with-temp-buffer
            (insert-file-contents cmakelists)
            (goto-char (point-min))
            (when (re-search-forward
                   "^[ \t]*add_executable[ \t]*([ \t]*\\([A-Za-z0-9_.-]+\\)"
                   nil t)
              (match-string-no-properties 1)))))
      (file-name-nondirectory (directory-file-name root))))

(defun +my/cmake-compile-command (root)
  "Return a CMake configure/build/run command for the project at ROOT.
Return nil when there is no CMakeLists.txt at ROOT."
  (when (file-exists-p (expand-file-name "CMakeLists.txt" root))
    (format "cmake -S . -B build && cmake --build build && ./build/%s"
            (shell-quote-argument (+my/cmake-executable-name root)))))

(defun +my/cc-setup-cmake-compile ()
  "Set buffer-local `compile-command' for CMake C/C++ projects."
  (when-let* ((root (or (and (fboundp 'projectile-project-root)
                              (projectile-project-root))
                         default-directory))
              (cmd (+my/cmake-compile-command root)))
    (setq-local compile-command cmd)))

(add-hook 'c-mode-hook #'+my/cc-setup-cmake-compile)
(add-hook 'c-ts-mode-hook #'+my/cc-setup-cmake-compile)
(add-hook 'c++-mode-hook #'+my/cc-setup-cmake-compile)
(add-hook 'c++-ts-mode-hook #'+my/cc-setup-cmake-compile)
