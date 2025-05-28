(setq inhibit-startup-message t)

(scroll-bar-mode -1)
(tool-bar-mode -1)
(tooltip-mode -1)
(set-fringe-mode 10)
(menu-bar-mode -1)

;; Mac OS specific settings
(setq mac-right-option-modifier nil)
(setenv "PATH" (concat (getenv "PATH") ":/opt/local/bin/"))

;; Line number
(column-number-mode)
(global-display-line-numbers-mode t)
(dolist (mode '(org-mode-hook
                term-mode-hook
                treemacs-mode-hook
                neotree-mode-hook
                shell-mode-hook
                eshell-mode-hook))
  (add-hook mode (lambda () (display-line-numbers-mode 0))))

;; Disable backup
(setq make-backup-files nil)

;; Font
(set-face-attribute 'default nil :font "Mononoki Nerd Font" :height 142)
(set-fontset-font t 'japanese-jisx0208 (font-spec :family "Noto Sans CJK JP"))

;; Make ESC quit prompts
(global-set-key (kbd "<escape>") 'keyboard-escape-quit)

;; Initialize package sources
(require 'package)
(setq package-archives '(("melpa" . "https://melpa.org/packages/")
                         ("org" . "https://orgmode.org/elpa/")
                         ("elpa" . "https://elpa.gnu.org/packages/")))
(package-initialize)
(unless package-archive-contents
  (package-refresh-contents))

(unless (package-installed-p 'use-package)
  (package-install 'use-package))

(require 'use-package)
(setq use-package-always-ensure t)

;; Themes and UI
(use-package doom-themes
  :config
  (setq doom-themes-enable-bold t
        doom-themes-enable-italic t)
  (load-theme 'doom-one t))

(use-package all-the-icons)
(use-package doom-modeline
  :init (doom-modeline-mode 1)
  :custom ((doom-modeline-height 15)))

;; Keymaps
(use-package general
  :config
  (general-evil-setup t))

(nvmap :prefix "SPC"
       "SPC"   '(counsel-M-x :which-key "M-x")
       "h r r" '((lambda () (interactive) (load-file "~/.emacs.d/init.el")) :which-key "Reload emacs config")
       "b b"   '(ibuffer :which-key "Ibuffer")
       "b s"   '(counsel-switch-buffer :which-key "switch buffer list")
       "b k"   '(kill-buffer :which-key "kill buffer list")
       "b c"   '(hydra-buffer-cycle/body :which-key "cycle through buffer")
       "."     '(counsel-find-file :which-key "Find file")
       "d d"   '(dired :which-key "Open dired")
       "d j"   '(dired-jump :which-key "Dired jump to current")
       "d n f" '(dired-create-empty-file :which-key "Dired create new file")
       "v s"   '(evil-window-vsplit :which-key "Open vertical split")
       "h s"   '(evil-window-split :which-key "Open horizontal split")
       "w w"   '(evil-window-next :which-key "Move to the next window")
       "h w t" (lambda ()
                 (interactive)
                 (split-window-below)
                 (other-window 1)
                 (vterm))
       "v w t" (lambda ()
                 (interactive)
                 (split-window-right)
                 (other-window 1)
                 (vterm))
       "w t"   '(vterm :which-key "Open vterm in current window")
       "t s"   '(hydra-text-scale/body :which-key "Hydra for text scaling")
       "o a"   '(org-agenda :which-key "Org agenda")
       "a l"   '(org-agenda-list :which-key "Org agenda list")
       "t l"   '(org-tags-view :which-key "Org tasks")
       "a s"   '(org-schedule :which-key "Schedule tasks")
       "l p"   '(org-latex-preview :which-key "show latex in line")
       "i t"   '(org-toggle-inline-images :which-key "toggle in line image")
       "s c"   '(flyspell-mode :which-key "toggle spell check")
       "n f"   '(org-roam-node-find :which-key "search org in org-roam")
       "n i"   '(org-roam-node-insert :which-key "add link to org roam-file")
       "g s"    '(magit-status :which-key "Magit status")
       "g c"    '(magit-commit :which-key "Git commit")
       "g P"    '(magit-push-current-to-pushremote :which-key "Git push")
       "g p"    '(magit-pull-from-upstream :which-key "Git pull"))


;; Ivy and Counsel
(use-package ivy
  :diminish
  :bind (("C-s" . swiper)
         :map ivy-minibuffer-map
         ("TAB" . ivy-alt-done)	
         ("C-l" . ivy-alt-done)
         ("C-j" . ivy-next-line)
         ("C-k" . ivy-previous-line))
  :init (ivy-mode 1))

(use-package ivy-rich
  :init (ivy-rich-mode 1))

(use-package counsel
  :bind (("M-x" . counsel-M-x)
         ("C-x b" . counsel-ibuffer)
         ("C-x C-f" . counsel-find-file)))

;; Which-key
(use-package which-key
  :init (which-key-mode)
  :diminish which-key-mode
  :config
  (setq which-key-idle-delay 0.3))

;; Rainbow Delimiters
(use-package rainbow-delimiters
  :hook (prog-mode . rainbow-delimiters-mode))

;; Evil
(use-package evil
  :init
  (setq evil-want-integration t
        evil-want-keybinding nil
        evil-vsplit-window-right t
        evil-split-window-below t)
  (evil-mode)
  :config
  (add-hook 'org-mode-hook
            (lambda ()
              (define-key evil-normal-state-local-map (kbd "TAB") 'org-cycle))))

(use-package evil-collection
  :after evil
  :config
  (setq evil-collection-mode-list '(dashboard dired ibuffer))
  (evil-collection-init))

(define-key evil-normal-state-map (kbd "<remap> <evil-next-line>") 'evil-next-visual-line)
(define-key evil-normal-state-map (kbd "<remap> <evil-previous-line>") 'evil-previous-visual-line)
(define-key evil-motion-state-map (kbd "<remap> <evil-next-line>") 'evil-next-visual-line)
(define-key evil-motion-state-map (kbd "<remap> <evil-previous-line>") 'evil-previous-visual-line)
(setq-default evil-cross-lines t)

;; Hydra
(use-package hydra)

(defhydra hydra-text-scale (:timeout 4)
  "scale text"
  ("j" text-scale-increase "in")
  ("k" text-scale-decrease "out")
  ("f" nil "finished" :exit t))

(defhydra hydra-buffer-cycle (:timeout 4)
  "cycle buffer"
  ("j" switch-to-next-buffer)
  ("k" switch-to-prev-buffer)
  ("f" nil "finished" :exit t))

;; Projectile (still useful for note-taking projects)
(use-package projectile
  :diminish projectile-mode
  :config (projectile-mode)
  :custom ((projectile-completion-system 'ivy))
  :bind-keymap ("C-c p" . projectile-command-map)
  :init
  (when (file-directory-p "~/Prj")
    (setq projectile-project-search-path '("~/Prj")))
  (setq projectile-switch-project-action #'projectile-dired))

(use-package counsel-projectile
  :config (counsel-projectile-mode))

;; Org-mode setup
(defun efs/org-font-setup ()
  (font-lock-add-keywords 'org-mode
                          '(("^ *\\([-]\\) "
                             (0 (prog1 () (compose-region (match-beginning 1) (match-end 1) "•")))))))
(efs/org-font-setup)

(defun efs/org-mode-setup()
  (org-indent-mode)
  (visual-line-mode 1))

(defun efs/org-mode-visual-fill ()
  (setq visual-fill-column-width 100
        visual-fill-column-center-text t)
  (visual-fill-column-mode 1))

(use-package visual-fill-column
  :hook (org-mode . efs/org-mode-visual-fill))

(use-package org
  :hook (org-mode . efs/org-mode-setup)
  :config
  (define-key org-mode-map (kbd "TAB") 'org-cycle)
  (setq org-ellipsis "⤵")
  (setq org-agenda-files '("~/org"))
  (setq org-image-actual-width (list 550))
  (setq org-startup-with-inline-images t)
  (setq org-format-latex-options (plist-put org-format-latex-options :scale 1.70))
  (setq org-list-allow-alphabetical t))

(use-package org-fragtog)

;; Org Babel
(org-babel-do-load-languages
 'org-babel-load-languages
 '((emacs-lisp . t)
   (python . t)))
(setq org-confirm-babel-evaluate nil)
(setq org-edit-src-content-indentation 0)
(setq org-src-tab-acts-natively t)
(setq python-indent-guess-indent-offset t)
(setq python-indent-guess-indent-offset-verbose nil)

;; Org Roam
(use-package org-roam
  :custom
  (org-roam-directory "~/org-roam")
  :bind (("C-c n l" . org-roam-buffer-toggle)
         ("C-c n f" . org-roam-node-find)
         ("C-c n i" . org-roam-node-insert))
  :config
  (org-roam-setup))

(setq org-roam-capture-templates
      '(("d" "default" plain
         "%?"
         :target (file+head "${slug}.org"
                            "#+title: ${title}\n")
         :unnarrowed t)))

;; Spell check
(setq ispell-program-name "aspell")
(setq ispell-list-command "list")
(setq ispell-dictionary "it")

(use-package all-the-icons-ibuffer
  :hook (ibuffer-mode . all-the-icons-ibuffer-mode))

(use-package dashboard
  :init
  (setq dashboard-set-heading-icons t)
  (setq dashboard-set-file-icons t)
  (setq dashboard-banner-logo-title "Emacs Is More Than A Text Editor!")
  (setq dashboard-startup-banner 'logo)
  (setq dashboard-center-content t)
  (setq dashboard-items '((recents . 10)
                          (agenda . 5 )
                          (bookmarks . 3)
                          (projects . 3)
                          (registers . 3)))
  :config
  (dashboard-setup-startup-hook))
(setq initial-buffer-choice #'(lambda () (get-buffer-create "*dashboard*")))

(setq-default truncate-lines t)

;; Magit
(use-package magit
  :commands (magit-status)
  :config
  (with-eval-after-load 'evil
    (add-hook 'magit-mode-hook
              (lambda ()
                (evil-define-key 'normal magit-mode-map
                  ;; Movimento stile Vim
                  "j" 'magit-section-forward
                  "k" 'magit-section-backward
                  "h" 'magit-section-up
                  "l" 'magit-section-forward-sibling

                  ;; Azioni comuni
                  (kbd "TAB") 'magit-section-toggle
                  (kbd "RET") 'magit-visit-thing
                  "q" 'magit-mode-bury-buffer
                  "s" 'magit-stage
                  "u" 'magit-unstage
                  "c" 'magit-commit-create
                  "P" 'magit-push-current
                  "p" 'magit-pull
                  "g" 'magit-refresh

                  ;; Extra utili
                  "b" 'magit-branch
                  "f" 'magit-fetch
                  "x" 'magit-reset
                  "X" 'magit-discard)))))

(use-package all-the-icons)

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(org-agenda-files nil)
 '(package-selected-packages nil))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
