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

(use-package eat
  :commands (eat-project eat-mode)
  :init
  (evil-set-initial-state 'eat-mode 'emacs)
  :hook (eat-mode . garo/hide-line-numbers)
  :config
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
  "Start or focus AGENT in the project root or the directory viewed in Dired."
  (let ((directory (if (and (derived-mode-p 'dired-mode)
                            (not project-current-directory-override))
                       (dired-current-directory)
                     (project-root (project-current t)))))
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
  "Choose a coding AGENT to run in the project or Dired directory."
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
(keymap-set garo/leader-map "p d" #'garo/browse-projects)
(keymap-set garo/leader-map "p e" #'project-dired)
(keymap-set garo/leader-map "p f" #'project-find-file)
(keymap-set garo/leader-map "p b" #'consult-project-buffer)
(keymap-set garo/leader-map "p s" #'project-shell)
(keymap-set garo/leader-map "p t" #'eat-project)
(keymap-set garo/leader-map "p g" #'consult-ripgrep)
(keymap-set garo/leader-map "p c" #'project-compile)
(keymap-set garo/leader-map "p a" #'garo/project-agent)
(keymap-set garo/leader-map "a c" #'garo/project-claude)
(keymap-set garo/leader-map "a i" #'garo/project-opencode)
(keymap-set garo/leader-map "o a i" #'garo/project-codex)
(keymap-set garo/leader-map "g s" #'magit-status)
(keymap-set garo/leader-map "g l" #'magit-log-current)
