;;; code.el --- Programming modes and code inspection -*- lexical-binding: t; -*-

(electric-pair-mode 1)
(show-paren-mode 1)
(global-auto-revert-mode 1)
(add-hook 'prog-mode-hook #'flymake-mode)

(use-package python
  :ensure nil
  :config
  (setq python-flymake-command '("python3" "-m" "py_compile")))

(use-package typescript-mode
  :mode ("\\.tsx?\\'" . typescript-mode))

(use-package rust-mode
  :mode ("\\.rs\\'" . rust-mode))

(use-package lua-mode
  :mode ("\\.lua\\'" . lua-mode))

(use-package php-mode
  :mode ("\\.php\\'" . php-mode))

(use-package zig-mode
  :mode ("\\.zig\\'" . zig-mode))

(use-package eglot
  :ensure nil
  :commands eglot
  :hook ((python-mode python-ts-mode
          js-mode js-ts-mode typescript-mode typescript-ts-mode tsx-ts-mode
          go-ts-mode rust-mode rust-ts-mode
          lua-mode lua-ts-mode php-mode zig-mode)
         . eglot-ensure)
  :config
  (add-to-list 'eglot-server-programs '((lua-mode lua-ts-mode) . ("lua-language-server")))
  (add-to-list 'eglot-server-programs '(php-mode . ("intelephense" "--stdio")))
  (add-to-list 'eglot-server-programs '(zig-mode . ("zls")))
  (evil-define-minor-mode-key 'normal 'eglot--managed-mode
    (kbd "gd") #'xref-find-definitions
    (kbd "gD") #'eglot-find-declaration
    (kbd "gr") #'xref-find-references
    (kbd "gI") #'eglot-find-implementation
    (kbd "gy") #'eglot-find-typeDefinition
    (kbd "K") #'eldoc-doc-buffer
    (kbd "C-k") #'eldoc-doc-buffer))

(defun garo/enable-project-eslint ()
  "Run the project's installed ESLint alongside the language server."
  (when (and buffer-file-name
             (not (file-remote-p default-directory))
             (derived-mode-p 'js-mode 'js-ts-mode 'typescript-mode
                             'typescript-ts-mode 'tsx-ts-mode))
    (when-let* ((bin "node_modules/.bin/eslint")
                (root (locate-dominating-file default-directory bin))
                (eslint (expand-file-name bin root))
                ((file-executable-p eslint)))
      (setq-local flymake-eslint-executable-name eslint)
      (flymake-eslint-enable))))

(use-package flymake-eslint
  :commands flymake-eslint-enable
  :init (setq flymake-eslint-prefer-json-diagnostics t)
  :hook ((js-mode js-ts-mode typescript-mode typescript-ts-mode tsx-ts-mode)
         . garo/enable-project-eslint)
  ;; Eglot replaces `flymake-diagnostic-functions' when it takes over a buffer.
  :hook (eglot-managed-mode . garo/enable-project-eslint))

(use-package treesit
  :ensure nil
  :if (fboundp 'treesit-available-p)
  :config
  (dolist (entry '((python python-mode . python-ts-mode)
                   (javascript js-mode . js-ts-mode)
                   (typescript typescript-mode . typescript-ts-mode)
                   (go go-mode . go-ts-mode)
                   (rust rust-mode . rust-ts-mode)
                   (lua lua-mode . lua-ts-mode)))
    (when (treesit-ready-p (car entry) t)
      (add-to-list 'major-mode-remap-alist (cdr entry))))
  (when (treesit-ready-p '(typescript tsx) t)
    (add-to-list 'auto-mode-alist '("\\.tsx\\'" . tsx-ts-mode)))
  (when (treesit-ready-p 'go t)
    (add-to-list 'auto-mode-alist '("\\.go\\'" . go-ts-mode))))

(keymap-set garo/leader-map "k" #'eldoc-doc-buffer)
(keymap-set garo/leader-map "g d" #'xref-find-definitions)
(keymap-set garo/leader-map "g i" #'eglot-find-implementation)
(keymap-set garo/leader-map "c a" #'eglot-code-actions)
(keymap-set garo/leader-map "c d" #'xref-find-definitions)
(keymap-set garo/leader-map "c e" #'flymake-show-buffer-diagnostics)
(keymap-set garo/leader-map "c n" #'flymake-goto-next-error)
(keymap-set garo/leader-map "c p" #'flymake-goto-prev-error)
(keymap-set garo/leader-map "c r" #'eglot-rename)
(keymap-set garo/leader-map "c f" #'eglot-format-buffer)
(keymap-set garo/leader-map "c l" #'eglot)
(keymap-set garo/leader-map "c i" #'consult-imenu)
(keymap-set garo/leader-map "c s" #'xref-find-apropos)
(keymap-set garo/leader-map "c E" #'flymake-show-project-diagnostics)
(keymap-set garo/leader-map "c x" #'consult-flymake)
