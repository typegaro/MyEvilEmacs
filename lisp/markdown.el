;;; markdown.el --- Markdown rendering in Emacs -*- lexical-binding: t; -*-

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
      (dom-add-child-before dom (dom-node 'base `((href . ,base)))))
    (pop-to-buffer-same-window (get-buffer-create name))
    (special-mode)
    (evil-local-set-key 'normal (kbd "q") #'quit-window)
    (let ((inhibit-read-only t)
          (shr-table-horizontal-line ?─)
          (shr-table-vertical-line ?│)
          (shr-table-corner ?┼))
      (erase-buffer)
      (when dom
        (shr-insert-document dom))
      (goto-char (point-min)))))

(defvar-local garo/markdown-webkit-buffer nil
  "WebKit preview buffer associated with this Markdown buffer.")

(defun garo/markdown-webkit-preview ()
  "Show the current Markdown as a styled HTML page in embedded WebKit."
  (interactive)
  (unless (and (display-graphic-p) (fboundp 'xwidget-webkit-load-html))
    (user-error "Use SPC m p here, or open graphical Emacs with WebKit (emacs-webkit on Nix)"))
  (require 'xwidget)
  (let* ((source (current-buffer))
         (base (url-encode-url (concat "file://" default-directory)))
         (html-buffer (generate-new-buffer " *Markdown WebKit HTML*"))
         (html (unwind-protect
                   (progn
                     (markdown-standalone (buffer-name html-buffer) (buffer-name))
                     (with-current-buffer html-buffer
                       (buffer-string)))
                 (kill-buffer html-buffer))))
    (if (buffer-live-p garo/markdown-webkit-buffer)
        (switch-to-buffer garo/markdown-webkit-buffer)
      (xwidget-webkit-browse-url "about:blank" t)
      (let ((preview (current-buffer)))
        (with-current-buffer source
          (setq garo/markdown-webkit-buffer preview)))
      (evil-local-set-key 'normal (kbd "q") #'quit-window))
    (xwidget-webkit-load-html (xwidget-webkit-current-session) html base)))

(use-package markdown-mode
  :mode ("\\.md\\'" . markdown-mode)
  :init
  (setq markdown-fontify-code-blocks-natively t)
  :config
  (setopt markdown-header-scaling nil)
  (setq markdown-xhtml-header-content
        "<style>
          :root { color-scheme: light dark; }
          body { max-width: 72rem; margin: 2rem auto; padding: 0 1.25rem;
                 font: 1rem/1.6 system-ui, sans-serif; }
          table { border-collapse: collapse; display: block; overflow-x: auto;
                  margin: 1rem 0; }
          th, td { padding: .45rem .8rem; vertical-align: top;
                   border: 1px solid color-mix(in srgb, CanvasText 25%, Canvas); }
          th, tbody tr:nth-child(even) {
            background: color-mix(in srgb, CanvasText 7%, Canvas);
          }
          pre { overflow-x: auto; }
        </style>")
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
    (kbd "SPC m p") #'garo/markdown-reader
    (kbd "SPC m r") #'markdown-toggle-markup-hiding
    (kbd "SPC m b") #'garo/markdown-webkit-preview))
