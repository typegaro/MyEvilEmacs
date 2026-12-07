;;; projects.el --- Projects, Magit, and coding-agent terminals -*- lexical-binding: t; -*-

(defcustom garo/projects-directory (expand-file-name "~/Prj/")
  "Directory to scan for projects when opening the project picker."
  :type 'directory
  :group 'garo)

(use-package project
  :ensure nil
  :config
  (add-to-list 'project-switch-commands '(project-dired "Dired") t)
  (add-to-list 'project-switch-commands '(magit-project-status "Magit" ?m) t)
  (add-to-list 'project-switch-commands '(garo/project-agent "Coding agent" ?a) t))

(defun garo/switch-project ()
  "Switch projects, including repositories under `garo/projects-directory'."
  (interactive)
  (when (file-directory-p garo/projects-directory)
    (let ((inhibit-message t))
      (project-remember-projects-under garo/projects-directory)))
  (call-interactively #'project-switch-project))

(defun garo/browse-projects (directory)
  "Browse project DIRECTORY in Dired, including nested worktrees."
  (interactive
   (list (if (file-directory-p garo/projects-directory)
             garo/projects-directory
           (read-directory-name "Browse projects in: "))))
  (dired directory))

(use-package magit
  :commands (magit-status magit-project-status magit-log-current))

(defun garo/eat-send-escape ()
  "Send Escape to the terminal instead of invoking `keyboard-escape-quit'."
  (interactive)
  (eat-self-input 1 ?\e))

(defun garo/eat-normal-state ()
  "Browse terminal output with Evil and the regular leader keys."
  (interactive)
  (eat-emacs-mode)
  (evil-normal-state))

(defun garo/eat-terminal-input ()
  "Return keyboard input to the terminal process."
  (interactive)
  (eat-semi-char-mode)
  (evil-emacs-state))

(defun garo/eat-close-windows (_process)
  "Close split windows showing the terminal whose process just exited."
  (dolist (window (get-buffer-window-list (current-buffer) nil t))
    (ignore-errors (delete-window window))))

(use-package eat
  :commands (eat-project eat-mode)
  :custom
  (eat-kill-buffer-on-exit t)
  :init
  (evil-set-initial-state 'eat-mode 'emacs)
  :hook (eat-mode . garo/hide-line-numbers)
  :config
  (add-hook 'eat-exit-hook #'garo/eat-close-windows)
  (keymap-set eat-mode-map "C-\\" #'garo/eat-normal-state)
  (keymap-set eat-mode-map "C-c h" #'tab-previous)
  (keymap-set eat-mode-map "C-c l" #'tab-next)
  (keymap-set eat-semi-char-mode-map "C-c C-e" #'garo/eat-normal-state)
  (keymap-set eat-semi-char-mode-map "<escape>" #'garo/eat-send-escape)
  (keymap-set eat-char-mode-map "<escape>" #'garo/eat-send-escape)
  (evil-define-key 'normal eat-mode-map
    (kbd "i") #'garo/eat-terminal-input
    (kbd "C-\\") #'garo/eat-terminal-input
    (kbd "C-c C-j") #'garo/eat-terminal-input))

(defun garo/show-project-agent (agent)
  "Start or focus AGENT in the current directory.
In Dired that is the directory shown; from `project-switch-project' it is
the chosen project's root."
  (let ((directory (cond (project-current-directory-override)
                         ((derived-mode-p 'dired-mode) (dired-current-directory))
                         (t default-directory))))
    (when (file-remote-p directory)
      (user-error "Open this directory locally to run a coding agent"))
    (let* ((directory (file-name-as-directory (file-truename directory)))
           (name (format "%s:%s" agent (abbreviate-file-name directory)))
           (buffer-name (format "*%s*" name))
           (buffer (get-buffer buffer-name))
           (running (and buffer (process-live-p (get-buffer-process buffer))))
           (program (unless running
                      (or (executable-find agent)
                          (user-error "%s is not on Emacs's PATH" agent)))))
      (setq buffer (or buffer (get-buffer-create buffer-name)))
      (pop-to-buffer
       buffer '((display-buffer-reuse-window
                 display-buffer-in-side-window
                 display-buffer-pop-up-window)
                (side . right)
                (window-width . 0.4)))
      (unless running
        (eat-mode)
        (setq default-directory directory)
        (eat-exec buffer name program nil nil)))))

(defun garo/project-agent (agent)
  "Choose a coding AGENT to run in the current directory."
  (interactive
   (list (completing-read "Agent: " '("claude" "codex" "opencode") nil t)))
  (garo/show-project-agent agent))

(defun garo/project-claude ()
  (interactive)
  (garo/show-project-agent "claude"))

(defun garo/project-codex ()
  (interactive)
  (garo/show-project-agent "codex"))

(defun garo/project-opencode ()
  (interactive)
  (garo/show-project-agent "opencode"))

(keymap-set garo/leader-map "p p" #'garo/switch-project)
(defun garo/terminal-here ()
  "Open a new eat terminal in the current directory, in this window."
  (interactive)
  (eat nil '(4)))

(defun garo/terminal-right ()
  "Open a new eat terminal in the current directory, in a window on the right."
  (interactive)
  (select-window (split-window-right))
  (garo/terminal-here))

(defun garo/terminal-below ()
  "Open a new eat terminal in the current directory, in a window below."
  (interactive)
  (select-window (split-window-below))
  (garo/terminal-here))

(keymap-set garo/leader-map "p d" #'garo/browse-projects)
(keymap-set garo/leader-map "p e" #'project-dired)
(keymap-set garo/leader-map "p f" #'project-find-file)
(keymap-set garo/leader-map "p b" #'consult-project-buffer)
(keymap-set garo/leader-map "p s" #'project-shell)
(keymap-set garo/leader-map "p t" #'eat-project)
(keymap-set garo/leader-map "p g" #'consult-ripgrep)
(keymap-set garo/leader-map "p c" #'project-compile)
(keymap-set garo/leader-map "a a" #'garo/project-agent)
(keymap-set garo/leader-map "a c" #'garo/project-claude)
(keymap-set garo/leader-map "a x" #'garo/project-codex)
(keymap-set garo/leader-map "a o" #'garo/project-opencode)
(keymap-set garo/leader-map "o t" #'garo/terminal-here)
(keymap-set garo/leader-map "o v" #'garo/terminal-right)
(keymap-set garo/leader-map "o s" #'garo/terminal-below)
(keymap-set garo/leader-map "o S" #'shell)
(keymap-set garo/leader-map "g s" #'magit-status)
(keymap-set garo/leader-map "g l" #'magit-log-current)
