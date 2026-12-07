;;; editor.el --- Appearance, Evil, and navigation -*- lexical-binding: t; -*-

;; Leader keys follow SPC <thing> <action>.
;;   Things:  w window   t tab   b buffer   o open (terminals)   p project
;;            a agents   n notes/agenda   c code   s spelling   g git/goto
;;            z zoom     d dired   f find   h help
;;   Actions (same letter everywhere):
;;     c create        d delete         o delete all the others
;;     h/l prev/next   s switch (pick)  r rename        u undo last delete
;;
;;   w c vsplit, w C split below, w d close, w o only this, w h/j/k/l move, w u undo
;;   t c new,  t d close,  t o close others,  t h/l prev/next,  t s pick,  t r rename, t u reopen
;;   b c new,  b d kill,   b o kill others (tab), b h/l prev/next, b s pick (tab), b r rename
;;   b b ibuffer (tab), b B ibuffer (all), b O buffers in no tab, f b pick from all buffers
;;   o t terminal here, o v terminal right, o s terminal below, o S shell
;;   z + / z - / z 0 zoom (text size, or PDF pages in the PDF viewer)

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
                      (font-spec :family "Noto Sans CJK JP")))
  ;; Mononoki lacks symbols Claude Code draws (⏺ ✻ ✶ ✳ ✢ ✔ …). Without this,
  ;; Emacs falls back to a taller font (e.g. Noto Color Emoji) and the line
  ;; grows/shrinks as the glyph appears/disappears. Unifont's height is 1em,
  ;; so it never exceeds the default line height.
  (when (member "Unifont" (font-family-list))
    (dolist (range '((#x2300 . #x23FF)    ; misc technical (⏺ ⎿)
                     (#x25A0 . #x25FF)    ; geometric shapes (●)
                     (#x2600 . #x27BF)))  ; misc symbols + dingbats (✻ ✔)
      (set-fontset-font t range (font-spec :family "Unifont")))))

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
        dashboard-startup-banner (let ((image (expand-file-name "assets/banner.png"
                                                                garo/config-directory)))
                                   (if (file-exists-p image) image 'logo))
        dashboard-image-banner-max-height 200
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
        '(dashboard dired ibuffer org org-agenda help info xref compile grep magit
          (pdf pdf-view) markdown-mode))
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

;;; Buffers (grouped per tab with bufferlo)

(use-package bufferlo
  :init (bufferlo-mode 1))

(defvar garo/consult-source-tab-buffer
  `( :name "Tab buffers" :narrow ?b :category buffer :face consult-buffer
     :history buffer-name-history :state ,#'consult--buffer-state :default t
     :items ,(lambda ()
               (consult--buffer-query :predicate #'bufferlo-local-buffer-p
                                      :sort 'visibility
                                      :as #'consult--buffer-pair)))
  "Consult source listing only the current tab's buffers.")

(defun garo/switch-tab-buffer ()
  "Pick a buffer from the current tab, or a recent file."
  (interactive)
  (require 'consult)
  (consult-buffer '(garo/consult-source-tab-buffer consult-source-recent-file)))

(defun garo/new-buffer ()
  "Create and show a new empty buffer."
  (interactive)
  (let ((buffer (generate-new-buffer "untitled")))
    (switch-to-buffer buffer)
    (funcall (default-value 'major-mode))))

(defun garo/kill-other-buffers ()
  "Kill the current tab's other buffers, sparing ones with a live process."
  (interactive)
  (dolist (buffer (bufferlo-buffer-list))
    (unless (or (eq buffer (current-buffer))
                (string-prefix-p " " (buffer-name buffer))
                (process-live-p (get-buffer-process buffer)))
      (kill-buffer buffer))))

(keymap-set garo/leader-map "b c" #'garo/new-buffer)
(keymap-set garo/leader-map "b d" #'kill-current-buffer)
(keymap-set garo/leader-map "b o" #'garo/kill-other-buffers)
(keymap-set garo/leader-map "b h" #'switch-to-prev-buffer)
(keymap-set garo/leader-map "b l" #'switch-to-next-buffer)
(keymap-set garo/leader-map "b s" #'garo/switch-tab-buffer)
(keymap-set garo/leader-map "b r" #'rename-buffer)
(keymap-set garo/leader-map "b b" #'bufferlo-ibuffer)
(keymap-set garo/leader-map "b B" #'ibuffer)
(keymap-set garo/leader-map "b O" #'bufferlo-ibuffer-orphans)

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

;;; PDF

;; On NixOS, `pdf-tools-install' builds its epdfinfo server through nix-shell.
(use-package pdf-tools
  :magic ("%PDF" . pdf-view-mode)
  :hook (pdf-view-mode . garo/hide-line-numbers)
  :config
  (setq-default pdf-view-display-size 'fit-page)
  (pdf-tools-install :no-query)
  ;; evil-collection supplies the Vim keys (j/k, gg/G, /, n/N, o outline,
  ;; m/' marks, y yank). These add Zathura-style page jumps and C-u.
  (evil-define-key 'normal pdf-view-mode-map
    "J" #'pdf-view-next-page-command
    "K" #'pdf-view-previous-page-command
    (kbd "C-d") #'pdf-view-scroll-up-or-next-page
    (kbd "C-u") #'pdf-view-scroll-down-or-previous-page))

(defun garo/zoom-in ()
  "Zoom in: enlarge PDF pages, or increase text size elsewhere."
  (interactive)
  (cond ((derived-mode-p 'pdf-view-mode) (pdf-view-enlarge 1.25))
        (t (text-scale-increase 1))))

(defun garo/zoom-out ()
  "Zoom out: shrink PDF pages, or decrease text size elsewhere."
  (interactive)
  (cond ((derived-mode-p 'pdf-view-mode) (pdf-view-shrink 1.25))
        (t (text-scale-decrease 1))))

(defun garo/zoom-reset ()
  "Reset zoom: fit the PDF page, or reset text size elsewhere."
  (interactive)
  (cond ((derived-mode-p 'pdf-view-mode) (pdf-view-scale-reset))
        (t (text-scale-set 0))))

;;; Windows, tabs, and zoom

(keymap-set garo/leader-map "w c" #'evil-window-vsplit)
(keymap-set garo/leader-map "w C" #'evil-window-split)
(keymap-set garo/leader-map "w v" #'evil-window-vsplit)   ; Vim habit
(keymap-set garo/leader-map "w s" #'evil-window-split)    ; Vim habit
(keymap-set garo/leader-map "w d" #'delete-window)
(keymap-set garo/leader-map "w o" #'delete-other-windows)
(keymap-set garo/leader-map "w w" #'evil-window-next)
(keymap-set garo/leader-map "w h" #'evil-window-left)
(keymap-set garo/leader-map "w j" #'evil-window-down)
(keymap-set garo/leader-map "w k" #'evil-window-up)
(keymap-set garo/leader-map "w l" #'evil-window-right)
(keymap-set garo/leader-map "w u" #'winner-undo)
(keymap-global-set "C-c w" #'delete-window)

(keymap-set garo/leader-map "t c" #'tab-new)
(keymap-set garo/leader-map "t d" #'tab-close)
(keymap-set garo/leader-map "t o" #'tab-close-other)
(keymap-set garo/leader-map "t h" #'tab-previous)
(keymap-set garo/leader-map "t l" #'tab-next)
(keymap-set garo/leader-map "t s" #'tab-switch)
(keymap-set garo/leader-map "t r" #'tab-rename)
(keymap-set garo/leader-map "t u" #'tab-undo)

(keymap-set garo/leader-map "z +" #'garo/zoom-in)
(keymap-set garo/leader-map "z =" #'garo/zoom-in)
(keymap-set garo/leader-map "z -" #'garo/zoom-out)
(keymap-set garo/leader-map "z 0" #'garo/zoom-reset)
