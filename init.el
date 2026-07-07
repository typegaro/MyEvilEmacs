;;; init.el --- Vanilla-first Emacs config -*- lexical-binding: t; -*-

;;; Startup

(setq inhibit-startup-message t
      make-backup-files nil
      auto-save-default nil
      ring-bell-function 'ignore
      use-dialog-box nil)

(setq-default truncate-lines t
              tab-width 4
              indent-tabs-mode nil)

;; Keep Customize writes out of this file.
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(when (file-exists-p custom-file)
  (load custom-file))

;;; Packages

(require 'package)
(setq package-archives
      '(("melpa" . "https://melpa.org/packages/")
        ("gnu" . "https://elpa.gnu.org/packages/")))

(package-initialize)
(unless package-archive-contents
  (package-refresh-contents))

(unless (package-installed-p 'use-package)
  (package-install 'use-package))

(require 'use-package)
(setq use-package-always-ensure t)

;;; Platform

(when (eq system-type 'darwin)
  (setq mac-right-option-modifier nil)
  (setenv "PATH" (concat (getenv "PATH") ":/opt/local/bin/")))

;;; UI

(scroll-bar-mode -1)
(tool-bar-mode -1)
(tooltip-mode -1)
(menu-bar-mode -1)
(set-fringe-mode 10)

(column-number-mode)
(setq-default display-line-numbers-type 'relative)
(global-display-line-numbers-mode 1)
(dolist (hook '(org-mode-hook
                term-mode-hook
                shell-mode-hook
                eshell-mode-hook))
  (add-hook hook (lambda () (display-line-numbers-mode 0))))

(when (member "Mononoki Nerd Font" (font-family-list))
  (set-face-attribute 'default nil :font "Mononoki Nerd Font" :height 142))
(when (member "Noto Sans CJK JP" (font-family-list))
  (set-fontset-font t 'japanese-jisx0208 (font-spec :family "Noto Sans CJK JP")))

(global-set-key (kbd "<escape>") #'keyboard-escape-quit)

(use-package doom-themes
  :config
  (setq doom-themes-enable-bold t
        doom-themes-enable-italic t)
  (load-theme 'doom-one t))

(use-package doom-modeline
  :init
  (doom-modeline-mode 1)
  :config
  (setq doom-modeline-height 15))

(use-package nerd-icons)

(use-package dashboard
  :after nerd-icons
  :init
  (setq dashboard-banner-logo-title "Emacs Is More Than A Text Editor!"
        dashboard-startup-banner 'logo
        dashboard-center-content t
        dashboard-icon-type 'nerd-icons
        dashboard-set-heading-icons t
        dashboard-set-file-icons t
        dashboard-display-icons-p t
        dashboard-items '((recents . 10)
                          (agenda . 5)
                          (bookmarks . 3)
                          (projects . 3)))
  :config
  (dashboard-setup-startup-hook)
  (setq initial-buffer-choice (lambda () (get-buffer-create "*dashboard*"))))

;;; Vim Editing

(use-package evil
  :init
  (setq evil-want-integration t
        evil-want-keybinding nil
        evil-vsplit-window-right t
        evil-split-window-below t
        evil-respect-visual-line-mode t
        evil-undo-system 'undo-redo)
  :config
  (evil-mode 1)
  (define-key evil-normal-state-map (kbd "<remap> <evil-next-line>") #'evil-next-visual-line)
  (define-key evil-normal-state-map (kbd "<remap> <evil-previous-line>") #'evil-previous-visual-line)
  (define-key evil-motion-state-map (kbd "<remap> <evil-next-line>") #'evil-next-visual-line)
  (define-key evil-motion-state-map (kbd "<remap> <evil-previous-line>") #'evil-previous-visual-line)
  (setq-default evil-cross-lines t))

(use-package evil-collection
  :after evil
  :config
  (setq evil-collection-mode-list '(dashboard dired ibuffer org org-agenda help info xref compile grep))
  (evil-collection-init))

;;; Built-In Completion And Navigation

(fido-vertical-mode 1)
(recentf-mode 1)
(savehist-mode 1)
(save-place-mode 1)
(winner-mode 1)

(setq completion-styles '(basic partial-completion flex)
      completions-detailed t
      read-file-name-completion-ignore-case t
      read-buffer-completion-ignore-case t)

(use-package corfu
  :init
  (global-corfu-mode 1)
  :config
  (setq corfu-auto t
        corfu-auto-delay 0.2
        corfu-auto-prefix 2
        corfu-cycle t))

(use-package cape
  :after corfu
  :config
  (add-to-list 'completion-at-point-functions #'cape-file)
  (add-to-list 'completion-at-point-functions #'cape-dabbrev)
  (add-to-list 'completion-at-point-functions #'cape-keyword))

(use-package which-key
  :config
  (which-key-mode 1)
  (setq which-key-idle-delay 0.3))

;;; Leader Keys


(defvar garo/leader-map (make-sparse-keymap))
(define-key evil-normal-state-map (kbd "SPC") garo/leader-map)
(define-key evil-visual-state-map (kbd "SPC") garo/leader-map)

(defun garo/reload-config ()
  (interactive)
  (load-file user-init-file))

(defun garo/open-shell-split-below ()
  (interactive)
  (split-window-below)
  (other-window 1)
  (shell))

(defun garo/open-shell-split-right ()
  (interactive)
  (split-window-right)
  (other-window 1)
  (shell))

(defun garo/text-scale-increase ()
  (interactive)
  (text-scale-increase 1))

(defun garo/text-scale-decrease ()
  (interactive)
  (text-scale-decrease 1))

(defun garo/buffer-next ()
  (interactive)
  (switch-to-next-buffer))

(defun garo/buffer-previous ()
  (interactive)
  (switch-to-prev-buffer))

(defun garo/rgrep-current-directory (regexp)
  (interactive "sSearch regex: ")
  (rgrep regexp "*" default-directory))

(define-key garo/leader-map (kbd "SPC") #'execute-extended-command)
(define-key garo/leader-map (kbd ".") #'find-file)
(define-key garo/leader-map (kbd "k") #'eldoc-doc-buffer)
(define-key garo/leader-map (kbd "h r") #'garo/reload-config)

(define-key garo/leader-map (kbd "f g") #'garo/rgrep-current-directory)

(define-key garo/leader-map (kbd "g d") #'xref-find-definitions)
(define-key garo/leader-map (kbd "g i") #'eglot-find-implementation)

(define-key garo/leader-map (kbd "b b") #'ibuffer)
(define-key garo/leader-map (kbd "b s") #'switch-to-buffer)
(define-key garo/leader-map (kbd "b k") #'kill-current-buffer)
(define-key garo/leader-map (kbd "b j") #'garo/buffer-next)
(define-key garo/leader-map (kbd "b p") #'garo/buffer-previous)

(define-key garo/leader-map (kbd "d d") #'dired)
(define-key garo/leader-map (kbd "d j") #'dired-jump)

(with-eval-after-load 'dired
  (evil-define-key 'normal dired-mode-map
    "a" #'wdired-change-to-wdired-mode
    "i" #'wdired-change-to-wdired-mode))

(with-eval-after-load 'wdired
  (evil-define-key 'normal wdired-mode-map
    "ZZ" #'wdired-finish-edit
    "ZQ" #'wdired-abort-changes))

(defun garo/evil-write-or-wdired-finish (orig-fn &rest args)
  (if (bound-and-true-p wdired-mode)
      (wdired-finish-edit)
    (apply orig-fn args)))

(with-eval-after-load 'evil
  (advice-add 'evil-write :around #'garo/evil-write-or-wdired-finish))

(use-package nerd-icons-dired
  :hook (dired-mode . nerd-icons-dired-mode))

(use-package nerd-icons-ibuffer
  :hook (ibuffer-mode . nerd-icons-ibuffer-mode))

(define-key garo/leader-map (kbd "w v") #'evil-window-vsplit)
(define-key garo/leader-map (kbd "w s") #'evil-window-split)
(define-key garo/leader-map (kbd "w w") #'evil-window-next)
(define-key garo/leader-map (kbd "w h") #'evil-window-left)
(define-key garo/leader-map (kbd "w j") #'evil-window-down)
(define-key garo/leader-map (kbd "w k") #'evil-window-up)
(define-key garo/leader-map (kbd "w l") #'evil-window-right)

(define-key garo/leader-map (kbd "t t") #'shell)
(define-key garo/leader-map (kbd "t h") #'garo/open-shell-split-below)
(define-key garo/leader-map (kbd "t v") #'garo/open-shell-split-right)
(define-key garo/leader-map (kbd "t +") #'garo/text-scale-increase)
(define-key garo/leader-map (kbd "t -") #'garo/text-scale-decrease)
(define-key garo/leader-map (kbd "t p") #'flyspell-mode)

;;; Notes And Org

(setq garo/org-directory (expand-file-name "~/Org")
      garo/org-agenda-file (expand-file-name "agenda.org" garo/org-directory)
      garo/org-inbox-file (expand-file-name "inbox.org" garo/org-directory)
      garo/org-notes-file (expand-file-name "notes.org" garo/org-directory)
      garo/org-journal-file (expand-file-name "journal.org" garo/org-directory))

(make-directory garo/org-directory t)

(defun garo/open-inbox ()
  (interactive)
  (find-file garo/org-inbox-file))

(defun garo/find-note ()
  (interactive)
  (find-file garo/org-directory))

(defun garo/org-mode-setup ()
  (org-indent-mode)
  (visual-line-mode 1))

(defun garo/org-agenda-day ()
  (interactive)
  (let ((org-agenda-span 'day))
    (org-agenda-list)))

(defun garo/org-agenda-week ()
  (interactive)
  (let ((org-agenda-span 'week))
    (org-agenda-list)))

(defun garo/org-agenda-month ()
  (interactive)
  (let ((org-agenda-span 'month))
    (org-agenda-list)))

(use-package org
  :ensure nil
  :hook (org-mode . garo/org-mode-setup)
  :config
  (define-key org-mode-map (kbd "TAB") #'org-cycle)
  (setq org-directory garo/org-directory
        org-default-notes-file garo/org-inbox-file
        org-agenda-files (list garo/org-agenda-file)
        org-ellipsis " ..."
        org-image-actual-width (list 550)
        org-startup-with-inline-images t
        org-list-allow-alphabetical t
        org-log-done 'time
        org-src-tab-acts-natively t
        org-edit-src-content-indentation 0
        org-confirm-babel-evaluate nil
        org-capture-templates
        `(("n" "Note" entry (file+headline ,garo/org-notes-file "Notes")
           "* %?\n%U\n")
          ("t" "Task" entry (file+headline ,garo/org-inbox-file "Tasks")
           "* TODO %?\nSCHEDULED: %t\n")
          ("j" "Journal" entry (file+datetree ,garo/org-journal-file)
           "* %U\n%?\n")))
  (org-babel-do-load-languages
   'org-babel-load-languages
   '((emacs-lisp . t)
     (python . t)
     (shell . t))))

(define-key garo/leader-map (kbd "n n") #'org-capture)
(define-key garo/leader-map (kbd "n a") #'org-agenda)
(define-key garo/leader-map (kbd "n f") #'garo/find-note)
(define-key garo/leader-map (kbd "n i") #'garo/open-inbox)

(define-key garo/leader-map (kbd "a a") #'org-agenda)
(define-key garo/leader-map (kbd "a d") #'garo/org-agenda-day)
(define-key garo/leader-map (kbd "a m") #'garo/org-agenda-month)
(define-key garo/leader-map (kbd "a s") #'org-schedule)
(define-key garo/leader-map (kbd "a w") #'garo/org-agenda-week)

;;; Development

(electric-pair-mode 1)
(show-paren-mode 1)
(global-auto-revert-mode 1)
(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'prog-mode-hook #'flymake-mode)

(use-package python
  :ensure nil
  :config
  (setq python-flymake-command '("python3" "-m" "py_compile")))

;; Eglot is built into modern Emacs. Install language servers outside Emacs:
;; pyright, typescript-language-server, gopls, rust-analyzer, lua-language-server, etc.
(use-package eglot
  :ensure nil
  :commands eglot
  :hook ((python-mode . eglot-ensure)
         (python-ts-mode . eglot-ensure)
         (js-mode . eglot-ensure)
         (typescript-ts-mode . eglot-ensure)
         (tsx-ts-mode . eglot-ensure)
         (go-ts-mode . eglot-ensure)
         (rust-ts-mode . eglot-ensure)
         (lua-mode . eglot-ensure))
  :config
  (add-to-list 'eglot-server-programs '(lua-mode . ("lua-language-server"))))

(use-package project
  :ensure nil)

(use-package treesit
  :ensure nil
  :when (fboundp 'treesit-available-p)
  :config
  (setq major-mode-remap-alist
        (delq nil
              `((,(when (treesit-language-available-p 'python) 'python-mode) . python-ts-mode)
                (,(when (treesit-language-available-p 'javascript) 'js-mode) . js-ts-mode)
                (,(when (treesit-language-available-p 'typescript) 'typescript-mode) . typescript-ts-mode)
                (,(when (treesit-language-available-p 'go) 'go-mode) . go-ts-mode)
                (,(when (treesit-language-available-p 'rust) 'rust-mode) . rust-ts-mode)))))

(define-key garo/leader-map (kbd "p p") #'project-switch-project)
(define-key garo/leader-map (kbd "p f") #'project-find-file)
(define-key garo/leader-map (kbd "p s") #'project-shell)
(define-key garo/leader-map (kbd "p g") #'project-find-regexp)

(define-key garo/leader-map (kbd "c a") #'eglot-code-actions)
(define-key garo/leader-map (kbd "c d") #'xref-find-definitions)
(define-key garo/leader-map (kbd "c e") #'flymake-show-buffer-diagnostics)
(define-key garo/leader-map (kbd "c n") #'flymake-goto-next-error)
(define-key garo/leader-map (kbd "c p") #'flymake-goto-prev-error)
(define-key garo/leader-map (kbd "c r") #'eglot-rename)
(define-key garo/leader-map (kbd "c f") #'eglot-format-buffer)

;;; Writing

(use-package flyspell
  :ensure nil
  :commands (flyspell-mode flyspell-buffer flyspell-correct-word-before-point))

(defun garo/spell-dictionary (dictionary)
  (interactive
   (list (completing-read "Dictionary: " '("en_US" "it_IT") nil t nil nil ispell-dictionary)))
  (setq ispell-dictionary dictionary)
  (ispell-change-dictionary dictionary)
  (when (bound-and-true-p flyspell-mode)
    (flyspell-buffer)))

(setq ispell-program-name "hunspell"
      ispell-list-command "list"
      ispell-dictionary "en_US"
      ispell-hunspell-dict-paths-alist
      `(("en_US" ,(expand-file-name "~/.nix-profile/share/hunspell/en_US.aff"))
        ("it_IT" ,(expand-file-name "~/.nix-profile/share/hunspell/it_IT.aff"))))

(setenv "DICPATH"
        (mapconcat
         #'identity
         (list (expand-file-name "~/.nix-profile/share/hunspell")
               (format "/etc/profiles/per-user/%s/share/hunspell" user-login-name)
               "/run/current-system/sw/share/hunspell")
         ":"))

(define-key garo/leader-map (kbd "s s") #'flyspell-mode)
(define-key garo/leader-map (kbd "s b") #'flyspell-buffer)
(define-key garo/leader-map (kbd "s c") #'flyspell-correct-word-before-point)
(define-key garo/leader-map (kbd "s d") #'garo/spell-dictionary)
(define-key garo/leader-map (kbd "s e") (lambda () (interactive) (garo/spell-dictionary "en_US")))
(define-key garo/leader-map (kbd "s i") (lambda () (interactive) (garo/spell-dictionary "it_IT")))

;;; init.el ends here
