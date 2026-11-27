;;; my-org.el -*- lexical-binding: t; -*-
;;; my-org.el --- Org base (formerly Doom's my-org.el)  -*- lexical-binding: t; -*-

;;; Code:

(my/create-directories)

(setq org-agenda-files
      (append (when (file-directory-p my/org-agenda-dir)
                (directory-files-recursively my/org-agenda-dir "\.org$"))
              (when (file-directory-p my/org-notes-dir)
                (directory-files-recursively my/org-notes-dir "\.org$"))))

;; Extra text-search scope: journal (stays out of agenda views).
(setq org-agenda-text-search-extra-files
      (when (file-directory-p my/org-journal-dir)
        (directory-files-recursively my/org-journal-dir "\\.org$")))

;; Lazy boolean matching in org-search-view.
(setq org-agenda-search-view-always-boolean t)

;; Inline results; restore layout on quit.
(setq org-agenda-window-setup 'current-window
      org-agenda-restore-windows-after-quit t)

(use-package org
  :ensure nil
  :custom
  (org-startup-indented t)
  (org-modules '(org-habit))
  (org-directory my/org-base-dir)
  (org-clock-sound nil)
  (org-edit-src-content-indentation 2)
  :config
  (define-key org-mode-map (kbd "<M-left>") #'org-do-promote)
  (define-key org-mode-map (kbd "<M-right>") #'org-do-demote))

;; Open file links in the same window; centaur-tabs shows them as a new tab.
(setq org-link-frame-setup
      (cons (cons 'file 'find-file)
            (assq-delete-all 'file org-link-frame-setup)))

;; Agenda custom commands based on work directory.
(setq org-agenda-files-work
      (directory-files-recursively my/org-work-dir "\\.org$"))

(setq org-agenda-custom-commands
      '(("w" "Work Agenda"
         ((agenda "" ((org-agenda-files org-agenda-files-work)))
          (todo "" ((org-agenda-files org-agenda-files-work)))))))

(setq-default fill-column 120)

;; Custom todo keywords and faces.
(defface +org-todo-wait '((t (:inherit (bold warning org-todo))))
  "Face for WAIT tasks."
  :group 'org-faces)
(defface +org-todo-active '((t (:inherit (bold org-todo))))
  "Face for NEXT tasks."
  :group 'org-faces)
(defface +org-todo-onhold '((t (:inherit (italic org-todo))))
  "Face for EVENT tasks."
  :group 'org-faces)
(defface +org-todo-project '((t (:inherit (bold font-lock-doc-face org-todo))))
  "Face for PROJ tasks."
  :group 'org-faces)
(defface +org-todo-cancel '((t (:inherit (shadow org-done))))
  "Face for CANCELLED tasks."
  :group 'org-faces)

(setq org-todo-keywords
      '((sequence
         "TODO(t)" "NEXT(n)" "PROJ(p)" "WAIT(w)" "IDEA(i)" "EVENT(e)"
         "|"
         "DONE(d)" "CANCELLED(c)")))

(setq org-todo-keyfaces
      '(("TODO" . +org-todo-active)
        ("NEXT" . +org-todo-active)
        ("PROJ" . +org-todo-project)
        ("WAIT" . +org-todo-wait)
        ("IDEA" . +org-todo-onhold)
        ("EVENT" . +org-todo-onhold)
        ("DONE" . org-done)
        ("CANCELLED" . +org-todo-cancel)))

;; Map #+LANGUAGE values to the dictionaries hunspell actually has.
(defconst my/org-language-dictionaries
  '(("en" . "en_US")
    ("es" . "es_ES"))
  "Org language names and their hunspell dictionary.")

(defun my/org-mode-set-language ()
  "Set Hunspell dictionary from #+LANGUAGE in the buffer."
  (when (derived-mode-p 'org-mode)
    (let* ((lang (cdr (assoc "LANGUAGE" (org-collect-keywords '("LANGUAGE")))))
           (name (and lang (downcase (car lang)))))
      (when name
        (setq-local ispell-dictionary
                    (or (cdr (assoc name my/org-language-dictionaries))
                        name))))))

(add-hook 'org-mode-hook #'my/org-mode-set-language)

;; Deft (notes search)
(use-package deft
  :ensure t
  :commands (deft)
  :custom
  (deft-directory my/org-base-dir)
  (deft-recursive t)
  (deft-extensions '("org" "md" "txt"))
  (deft-default-extension "org")
  (deft-ignore-file-regexp "\\.#\\|~$"))

;; C-c m n d opens the notes search.
(my-leader
 '(("n d" . deft)))

;; Full-text search across all Org files, visual results.
(my-leader
 '(("s o" . org-search-view)
   ("s /" . (lambda ()
               (interactive)
               (require 'org-agenda)
               (call-interactively #'org-occur-in-agenda-files)))))

(add-hook 'org-mode-hook #'visual-line-mode)

;; Cleaner Org visuals and reveal markers at point.
(use-package org-modern
  :ensure t
  :hook (org-mode . org-modern-mode)
  :custom
  (org-modern-star 'replace)
  (org-modern-table nil))

(use-package org-appear
  :ensure t
  :hook (org-mode . org-appear-mode)
  :custom
  (org-appear-autolinks t)
  (org-appear-autosubmarkers t)
  (org-appear-autoentities t))

(use-package org-ql
  :ensure t
  :after org)

(use-package org-download
  :ensure t
  :after org
  :custom
  (org-download-method 'directory)
  (org-download-image-dir "images"))

;; Extra Org Babel languages for runbooks and scripting.
(with-eval-after-load 'org
  (org-babel-do-load-languages
   'org-babel-load-languages
   '((emacs-lisp . t)
     (shell . t)
     (python . t)
     (js . t)
     (css . t)
     (sqlite . t)
     (dot . t)))
  (when (locate-library "ob-verb")
    (org-babel-do-load-languages
     'org-babel-load-languages
     (append org-babel-load-languages '((verb . t)))))
  (setq org-confirm-babel-evaluate t))

;; PDF notes linked to Org headings.
(use-package org-noter
  :ensure t
  :after (:any org pdf-view)
  :custom
  (org-noter-notes-search-path (list my/org-notes-dir))
  (org-noter-auto-save-last-location t))

;; Highlight and annotate Org, text, and PDF files.
(use-package org-remark
  :ensure t
  :after org
  :custom
  (org-remark-notes-file-name (expand-file-name "org-remark/notes.org" my/emacs-data))
  :config
  (make-directory (expand-file-name "org-remark" my/emacs-data) t)
  (org-remark-global-tracking-mode 1))

;; Capture web pages as Org content.
(use-package org-web-tools
  :ensure t
  :after org
  :commands (org-web-tools-insert-link-for-url
             org-web-tools-insert-web-page-as-entry
             org-web-tools-read-url-as-org))

;; HTTP client in Org buffers.
(use-package verb
  :ensure t
  :after org
  :bind (:map org-mode-map
              ("C-c C-r" . verb-command-map)))

;;; ### Attachments

;; org-attach is built into Org; shared id-addressed dir keeps git clean.
(use-package org-attach
  :ensure nil
  :after org
  :custom
  (org-attach-id-dir (expand-file-name "data" my/org-base-dir))
  (org-attach-dir-relative nil)
  (org-attach-auto-tag "ATTACH")
  ;; Inherit attachments from parent nodes so sub-tasks see shared files.
  (org-attach-use-inheritance 'selective)
  (org-attach-store-link-p 'attached)
  :config
  (my-leader
   '(("m a" . org-attach))))

;;; ### Clock

;; Persistent clock: resumes across sessions; save in XDG data, never in the repo.
(use-package org-clock
  :ensure nil
  :after org
  :custom
  (org-clock-persist 'history)
  (org-clock-persist-file (expand-file-name "org-clock-save.el" my/emacs-data))
  (org-clock-into-drawer "LOGBOOK")
  :config
  ;; Resume the clock from the previous session, if any.
  (org-clock-persistence-insinuate)
  (my-leader
   '(("m i" . org-clock-in)
     ("m o" . org-clock-out)
     ("m c" . org-clock-goto)
     ("m x" . org-clock-cancel))))

(provide 'my-org)
;;; my-org.el ends here
