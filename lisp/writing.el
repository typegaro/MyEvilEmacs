;;; writing.el --- Org, notes, and spell checking -*- lexical-binding: t; -*-

(defcustom garo/org-directory (expand-file-name "~/Org/")
  "Directory for Org notes, tasks, and the journal."
  :type 'directory
  :group 'garo)

(make-directory garo/org-directory t)

(defun garo/open-inbox ()
  (interactive)
  (find-file (expand-file-name "inbox.org" garo/org-directory)))

(defun garo/find-note ()
  (interactive)
  (find-file garo/org-directory))

(defun garo/org-mode-setup ()
  (org-indent-mode 1)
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
  (keymap-set org-mode-map "TAB" #'org-cycle)
  (setq org-directory garo/org-directory
        org-default-notes-file (expand-file-name "inbox.org" garo/org-directory)
        org-agenda-files (list (expand-file-name "agenda.org" garo/org-directory))
        org-ellipsis " ..."
        org-image-actual-width '(550)
        org-startup-with-inline-images t
        org-list-allow-alphabetical t
        org-log-done 'time
        org-src-tab-acts-natively t
        org-edit-src-content-indentation 0
        org-confirm-babel-evaluate nil
        org-capture-templates
        '(("n" "Note" entry (file+headline "notes.org" "Notes") "* %?\n%U\n")
          ("t" "Task" entry (file+headline "inbox.org" "Tasks")
           "* TODO %?\nSCHEDULED: %t\n")
          ("j" "Journal" entry (file+olp+datetree "journal.org") "* %U\n%?\n")))
  (org-babel-do-load-languages
   'org-babel-load-languages
   '((emacs-lisp . t)
     (python . t)
     (shell . t))))

(keymap-set garo/leader-map "n n" #'org-capture)
(keymap-set garo/leader-map "n a" #'org-agenda)
(keymap-set garo/leader-map "n f" #'garo/find-note)
(keymap-set garo/leader-map "n i" #'garo/open-inbox)
(keymap-set garo/leader-map "a a" #'org-agenda)
(keymap-set garo/leader-map "a d" #'garo/org-agenda-day)
(keymap-set garo/leader-map "a m" #'garo/org-agenda-month)
(keymap-set garo/leader-map "a s" #'org-schedule)
(keymap-set garo/leader-map "a w" #'garo/org-agenda-week)

(use-package flyspell
  :ensure nil
  :commands (flyspell-mode flyspell-buffer flyspell-correct-word-before-point))

(when (and (not (bound-and-true-p ispell-program-name))
           (executable-find "hunspell"))
  (setq ispell-program-name "hunspell"))

(defun garo/spell-dictionary (dictionary)
  "Use DICTIONARY for spell checking and refresh Flyspell."
  (ispell-change-dictionary dictionary t)
  (when (bound-and-true-p flyspell-mode)
    (flyspell-buffer)))

(keymap-set garo/leader-map "t p" #'flyspell-mode)
(keymap-set garo/leader-map "s s" #'flyspell-mode)
(keymap-set garo/leader-map "s b" #'flyspell-buffer)
(keymap-set garo/leader-map "s c" #'flyspell-correct-word-before-point)
(keymap-set garo/leader-map "s d" #'ispell-change-dictionary)
(keymap-set garo/leader-map "s e" (lambda () (interactive) (garo/spell-dictionary "en_US")))
(keymap-set garo/leader-map "s i" (lambda () (interactive) (garo/spell-dictionary "it_IT")))
