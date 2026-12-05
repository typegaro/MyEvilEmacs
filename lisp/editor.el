;;; editor.el --- Appearance, Evil, and navigation -*- lexical-binding: t; -*-

(setq inhibit-startup-message t
      make-backup-files nil
      auto-save-default nil
      ring-bell-function #'ignore
      use-dialog-box nil)
(setq-default truncate-lines t
              tab-width 4
              indent-tabs-mode nil
              display-line-numbers-type 'relative)

(when (eq system-type 'darwin)
  (setq mac-right-option-modifier nil))

(dolist (mode '(scroll-bar-mode tool-bar-mode tooltip-mode menu-bar-mode))
  (when (fboundp mode)
    (funcall mode -1)))
(when (fboundp 'set-fringe-mode)
  (set-fringe-mode 10))

(column-number-mode 1)
(global-display-line-numbers-mode 1)

(defun garo/hide-line-numbers ()
  "Hide line numbers in the current buffer."
  (display-line-numbers-mode -1))

(dolist (hook '(org-mode-hook term-mode-hook shell-mode-hook eshell-mode-hook))
  (add-hook hook #'garo/hide-line-numbers))

(when (display-graphic-p)
  (when (member "Mononoki Nerd Font" (font-family-list))
    (set-face-attribute 'default nil :font "Mononoki Nerd Font" :height 142))
  (when (member "Noto Sans CJK JP" (font-family-list))
    (set-fontset-font t 'japanese-jisx0208
                      (font-spec :family "Noto Sans CJK JP"))))

(keymap-global-set "<escape>" #'keyboard-escape-quit)

(use-package doom-themes
  :config
  (load-theme 'doom-one t))

(use-package doom-modeline
  :init
  (setq doom-modeline-height 15)
  (doom-modeline-mode 1))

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

;;; Editing and completion

(defvar garo/leader-map (make-sparse-keymap)
  "User keymap under Space in Evil.")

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
  (keymap-set evil-normal-state-map "SPC" garo/leader-map)
  (keymap-set evil-visual-state-map "SPC" garo/leader-map)
  (dolist (map (list evil-normal-state-map evil-motion-state-map))
    (keymap-set map "<remap> <evil-next-line>" #'evil-next-visual-line)
    (keymap-set map "<remap> <evil-previous-line>" #'evil-previous-visual-line))
  (setq-default evil-cross-lines t))

(use-package evil-collection
  :after evil
  :config
  (setq evil-collection-mode-list
        '(dashboard dired ibuffer org org-agenda help info xref compile grep magit))
  (evil-collection-init))

(recentf-mode 1)
(savehist-mode 1)
(save-place-mode 1)
(winner-mode 1)
(setq tab-bar-new-tab-choice #'get-scratch-buffer-create)
(tab-bar-mode 1)

(use-package vertico
  :init (vertico-mode 1))

(use-package consult
  :commands (consult-buffer consult-project-buffer consult-ripgrep
             consult-imenu consult-flymake consult-xref)
  :init
  (setq xref-show-xrefs-function #'consult-xref
        xref-show-definitions-function #'consult-xref))

(setq completion-styles '(basic partial-completion flex)
      completions-detailed t
      read-file-name-completion-ignore-case t
      read-buffer-completion-ignore-case t)

(use-package corfu
  :init
  (setq corfu-auto t
        corfu-auto-delay 0.2
        corfu-auto-prefix 2
        corfu-cycle t)
  (global-corfu-mode 1))

(use-package cape
  :after corfu
  :config
  (add-to-list 'completion-at-point-functions #'cape-file)
  (add-to-list 'completion-at-point-functions #'cape-dabbrev)
  (add-to-list 'completion-at-point-functions #'cape-keyword))

(use-package which-key
  :ensure nil
  :init
  (setq which-key-idle-delay 0.3)
  (which-key-mode 1))

(keymap-set garo/leader-map "SPC" #'execute-extended-command)
(keymap-set garo/leader-map "." #'find-file)
(keymap-set garo/leader-map "h r" #'garo/reload-config)
(keymap-set garo/leader-map "f f" #'project-find-file)
(keymap-set garo/leader-map "f b" #'consult-buffer)
(keymap-set garo/leader-map "f g" #'consult-ripgrep)
(keymap-set garo/leader-map "b b" #'ibuffer)
(keymap-set garo/leader-map "b s" #'consult-buffer)
(keymap-set garo/leader-map "b k" #'kill-current-buffer)
(keymap-set garo/leader-map "b j" #'switch-to-next-buffer)
(keymap-set garo/leader-map "b p" #'switch-to-prev-buffer)

;;; Dired

(keymap-set garo/leader-map "d d" #'dired)
(keymap-set garo/leader-map "d j" #'dired-jump)
(keymap-set garo/leader-map "e" #'dired-jump)

(with-eval-after-load 'dired
  (evil-define-key 'normal dired-mode-map
    (kbd "SPC") garo/leader-map
    "a" #'wdired-change-to-wdired-mode
    "i" #'wdired-change-to-wdired-mode))

(with-eval-after-load 'wdired
  (evil-define-key 'normal wdired-mode-map
    "ZZ" #'wdired-finish-edit
    "ZQ" #'wdired-abort-changes))

(defun garo/evil-write-or-wdired-finish (write &rest args)
  "Finish a Wdired edit, or call WRITE with ARGS."
  (if (bound-and-true-p wdired-mode)
      (wdired-finish-edit)
    (apply write args)))

(advice-add 'evil-write :around #'garo/evil-write-or-wdired-finish)

(use-package nerd-icons-dired
  :hook (dired-mode . nerd-icons-dired-mode))

(use-package nerd-icons-ibuffer
  :hook (ibuffer-mode . nerd-icons-ibuffer-mode))

;;; Windows and tabs

(defun garo/open-shell-split-below ()
  (interactive)
  (select-window (split-window-below))
  (shell))

(defun garo/open-shell-split-right ()
  (interactive)
  (select-window (split-window-right))
  (shell))

(keymap-set garo/leader-map "w v" #'evil-window-vsplit)
(keymap-set garo/leader-map "w s" #'evil-window-split)
(keymap-set garo/leader-map "w w" #'evil-window-next)
(keymap-set garo/leader-map "w h" #'evil-window-left)
(keymap-set garo/leader-map "w j" #'evil-window-down)
(keymap-set garo/leader-map "w k" #'evil-window-up)
(keymap-set garo/leader-map "w l" #'evil-window-right)
(keymap-set garo/leader-map "w c" #'delete-window)
(keymap-set garo/leader-map "w u" #'winner-undo)
(keymap-global-set "C-c w" #'delete-window)

(keymap-set garo/leader-map "t t" #'shell)
(keymap-set garo/leader-map "t h" #'tab-previous)
(keymap-set garo/leader-map "t l" #'tab-next)
(keymap-set garo/leader-map "t n" #'tab-new)
(keymap-set garo/leader-map "t d" #'tab-close)
(keymap-set garo/leader-map "t b" #'garo/open-shell-split-below)
(keymap-set garo/leader-map "t v" #'garo/open-shell-split-right)
(keymap-set garo/leader-map "t +" #'text-scale-increase)
(keymap-set garo/leader-map "t -" #'text-scale-decrease)
