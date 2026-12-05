;;; init.el --- Vanilla-first Emacs configuration -*- lexical-binding: t; -*-

(defgroup garo nil
  "Personal editor configuration."
  :group 'convenience)

(defconst garo/config-directory
  (file-name-directory (file-truename (or load-file-name user-init-file)))
  "Directory containing this init file and its modules.")

(defun garo/reload-config ()
  "Reload the init file and its modules."
  (interactive)
  (load-file (expand-file-name "init.el" garo/config-directory)))

;; Keep Customize and machine-specific settings out of version control.
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(load custom-file 'noerror 'nomessage)
(load (expand-file-name "local.el" user-emacs-directory) 'noerror 'nomessage)

(require 'package)
(setq package-archives
      '(("gnu" . "https://elpa.gnu.org/packages/")
        ("nongnu" . "https://elpa.nongnu.org/nongnu/")
        ("melpa" . "https://melpa.org/packages/")))
(package-initialize)
(package-read-all-archive-contents)

;; Install the newer Compat before packages can load Emacs 30's built-in copy.
;; Updating it after that copy loads can fail during the first installation.
(unless (package-installed-p 'compat '(31))
  (unless (assq 'compat package-archive-contents)
    (package-refresh-contents))
  (when-let* ((compat (cadr (assq 'compat package-archive-contents))))
    (package-install compat 'dont-select)))

(require 'use-package)
(setq use-package-always-ensure t)

;; Load the files explicitly so reloading the init also reloads the modules.
(dolist (module '("editor" "projects" "code" "markdown" "writing"))
  (load (expand-file-name (concat "lisp/" module ".el") garo/config-directory)
        nil 'nomessage))
