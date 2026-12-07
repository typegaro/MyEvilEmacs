;;; markdown.el --- Markdown rendering in Emacs -*- lexical-binding: t; -*-

;; Reader preview (SPC m p), rendered by Emacs's built-in HTML engine (shr).
;; shr ignores CSS, so the look comes from the faces and renderers below.
;;   j/k gg/G scroll, C-d/C-u half page, ]] / [[ next/prev heading,
;;   TAB / S-TAB next/prev link, RET open link, r re-render, q close,
;;   SPC m p back to the Markdown source, SPC z + / - / 0 zoom.

(defgroup garo-markdown nil
  "Markdown reader preview."
  :group 'garo)

(defcustom garo/markdown-text-width 88
  "Width of the reader's text column, in characters."
  :type 'natnum)

(defface garo/markdown-code-block
  '((t :inherit markdown-code-face :extend t))
  "Face for fenced code blocks in the reader.")

(defface garo/markdown-quote
  '((t :inherit font-lock-doc-face :slant italic))
  "Face for blockquote text in the reader.")

(defface garo/markdown-quote-bar
  '((t :inherit font-lock-keyword-face))
  "Face for the bar left of blockquotes in the reader.")

(defvar-local garo/markdown-source nil
  "Markdown buffer that this preview renders.")

;;; Renderers

(defun garo/markdown-fontify (code mode)
  "Return CODE highlighted as MODE would, or plain CODE on failure."
  (or (and mode (fboundp mode)
           (ignore-errors
             (with-temp-buffer
               (insert code)
               (delay-mode-hooks (funcall mode))
               (font-lock-ensure)
               (buffer-string))))
      code))

(defun garo/markdown-render-pre (dom)
  "Render a <pre> code block in DOM with syntax highlighting and a background."
  (let* ((code (car (dom-by-tag dom 'code)))
         (class (or (dom-attr code 'class) ""))
         (lang (and (string-match "language-\\([^ ]+\\)" class)
                    (match-string 1 class)))
         (mode (and lang (markdown-get-lang-mode lang)))
         (text (string-trim-right (dom-texts (or code dom) "") "\n+")))
    (shr-ensure-paragraph)
    (let ((start (point)))
      (insert (garo/markdown-fontify text mode) "\n")
      (add-face-text-property start (point) 'garo/markdown-code-block t)
      (add-text-properties start (point) '(line-prefix "  " wrap-prefix "  ")))
    (shr-ensure-paragraph)))

(defun garo/markdown-render-blockquote (dom)
  "Render a <blockquote> in DOM with a left bar instead of an indent."
  (shr-ensure-paragraph)
  (let ((start (point))
        (bar (propertize "▎ " 'face 'garo/markdown-quote-bar)))
    (shr-generic dom)
    (shr-ensure-paragraph)
    (shr-mark-fill start)
    (let ((end (save-excursion (skip-chars-backward "\n") (point))))
      (add-face-text-property start end 'garo/markdown-quote t)
      (add-text-properties start end `(line-prefix ,bar wrap-prefix ,bar)))))

(defun garo/markdown-render-input (dom)
  "Render task-list checkboxes in DOM."
  (when (equal (dom-attr dom 'type) "checkbox")
    (insert (if (dom-attr dom 'checked)
                (nerd-icons-mdicon "nf-md-checkbox_marked" :face 'success)
                (nerd-icons-mdicon "nf-md-checkbox_blank_outline"))
            " ")))

(defun garo/markdown-flatten-tables (dom)
  "Move rows out of <thead>/<tbody>/<tfoot> in DOM's tables.
shr draws a table with sections as tables nested in a table, which shows
up as a box inside a box once borders are visible."
  (dolist (table (dom-by-tag dom 'table))
    (setcdr (cdr table)
            (mapcan (lambda (child)
                      (if (and (consp child)
                               (memq (dom-tag child) '(thead tbody tfoot)))
                          (copy-sequence (dom-children child))
                        (list child)))
                    (dom-children table)))))

(defun garo/markdown-style-buffer ()
  "Style the current reader buffer: fonts, headings, code, and spacing."
  (let ((mono (face-attribute 'default :family)))
    (face-remap-add-relative 'fixed-pitch :family mono)
    (face-remap-add-relative 'markdown-code-face :family mono))
  (face-remap-add-relative 'shr-h1 :height 1.6 :inherit 'outline-1)
  (face-remap-add-relative 'shr-h2 :height 1.35 :inherit 'outline-2)
  (face-remap-add-relative 'shr-h3 :height 1.2 :inherit 'outline-3)
  (face-remap-add-relative 'shr-h4 :height 1.1 :inherit 'outline-4)
  (face-remap-add-relative 'shr-h5 :inherit 'outline-5)
  (face-remap-add-relative 'shr-h6 :inherit 'outline-6)
  (face-remap-add-relative 'shr-code 'markdown-inline-code-face)
  (setq-local line-spacing 0.2)
  (display-line-numbers-mode -1)
  ;; Center the text column in the window.
  (let ((margin (max 2 (/ (- (window-total-width) garo/markdown-text-width) 2))))
    (setq-local left-margin-width margin
                right-margin-width margin)
    (set-window-buffer nil (current-buffer))))

;;; Navigation

(defun garo/markdown-heading-at-p (pos)
  "Return non-nil if POS is the start of a rendered heading line."
  (and (save-excursion (goto-char pos) (bolp))
       (get-text-property pos 'outline-level)))

(defun garo/markdown-next-heading (&optional backward)
  "Move to the next rendered heading, or the previous one if BACKWARD."
  (interactive)
  (let ((pos (save-excursion
               (forward-line (if backward -1 1))
               (catch 'found
                 (while (if backward (not (bobp)) (not (eobp)))
                   (when (garo/markdown-heading-at-p (point))
                     (throw 'found (point)))
                   (forward-line (if backward -1 1)))
                 (and (garo/markdown-heading-at-p (point)) (point))))))
    (if pos (goto-char pos) (message "No more headings"))))

(defun garo/markdown-previous-heading ()
  "Move to the previous rendered heading."
  (interactive)
  (garo/markdown-next-heading t))

(defun garo/markdown-back-to-source ()
  "Leave the preview and show its Markdown buffer in this window."
  (interactive)
  (unless (buffer-live-p garo/markdown-source)
    (user-error "The Markdown buffer for this preview is gone"))
  (switch-to-buffer garo/markdown-source))

(defun garo/markdown-refresh-preview ()
  "Re-render this preview from its Markdown buffer."
  (interactive)
  (let ((source garo/markdown-source)
        (line (line-number-at-pos)))
    (unless (buffer-live-p source)
      (user-error "The Markdown buffer for this preview is gone"))
    (with-current-buffer source
      (garo/markdown-reader))
    (goto-char (point-min))
    (forward-line (1- line))))

;;; Reader

(defun garo/markdown-reader ()
  "Render the current Markdown buffer in a separate, read-only view."
  (interactive)
  (require 'shr)
  (unless (libxml-available-p)
    (user-error "This Emacs cannot render HTML internally"))
  (let* ((name (format "*Markdown: %s*" (buffer-name)))
         (base (url-encode-url (concat "file://" default-directory)))
         (html (generate-new-buffer " *Markdown HTML*"))
         (dom (unwind-protect
                  (progn
                    (markdown (buffer-name html))
                    (with-current-buffer html
                      (libxml-parse-html-region (point-min) (point-max))))
                (kill-buffer html))))
    (when dom
      (garo/markdown-flatten-tables dom)
      (dom-add-child-before dom (dom-node 'base `((href . ,base)))))
    (let ((source (current-buffer)))
      (pop-to-buffer-same-window (get-buffer-create name))
      (special-mode)
      (setq garo/markdown-source source))
    (garo/markdown-style-buffer)
    (evil-local-set-key 'normal (kbd "q") #'quit-window)
    (evil-local-set-key 'normal (kbd "r") #'garo/markdown-refresh-preview)
    (evil-local-set-key 'normal (kbd "SPC m p") #'garo/markdown-back-to-source)
    (evil-local-set-key 'normal (kbd "C-d") #'evil-scroll-down)
    (evil-local-set-key 'normal (kbd "C-u") #'evil-scroll-up)
    (evil-local-set-key 'normal (kbd "]]") #'garo/markdown-next-heading)
    (evil-local-set-key 'normal (kbd "[[") #'garo/markdown-previous-heading)
    (evil-local-set-key 'normal (kbd "<tab>") #'shr-next-link)
    (evil-local-set-key 'normal (kbd "TAB") #'shr-next-link)
    (evil-local-set-key 'normal (kbd "<backtab>") #'shr-previous-link)
    (evil-local-set-key 'normal (kbd "RET") #'shr-browse-url)
    (let ((inhibit-read-only t)
          (shr-use-fonts t)
          (shr-max-width garo/markdown-text-width)
          (shr-width nil)
          (shr-bullet "• ")
          (shr-hr-line ?─)
          (shr-table-horizontal-line ?─)
          (shr-table-vertical-line ?│)
          (shr-table-corner ?┼)
          (shr-external-rendering-functions
           (append '((pre . garo/markdown-render-pre)
                     (blockquote . garo/markdown-render-blockquote)
                     (input . garo/markdown-render-input))
                   shr-external-rendering-functions)))
      (erase-buffer)
      (when dom
        (shr-insert-document dom))
      (goto-char (point-min)))))

(use-package markdown-mode
  :mode ("\\.md\\'" . markdown-mode)
  :init
  (setq markdown-fontify-code-blocks-natively t)
  :config
  (setopt markdown-header-scaling nil)
  (let* ((state-home (or (getenv "XDG_STATE_HOME") "~/.local/state"))
         (profile-renderer (expand-file-name "nix/profiles/emacs-dev/bin/cmark-gfm"
                                            state-home))
         (renderer (or (executable-find "cmark-gfm")
                       (and (file-executable-p profile-renderer)
                            profile-renderer))))
    (when renderer
      (setq markdown-command
            (list renderer "--extension" "table" "--extension" "tasklist"
                  "--extension" "strikethrough" "--extension" "autolink"))))
  (evil-define-key 'normal markdown-mode-map
    (kbd "SPC m p") #'garo/markdown-reader))
