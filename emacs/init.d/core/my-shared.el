;;; shared.el -*- lexical-binding: t; -*-

;;; Commentary:
;; Shared state: directories, leader map.

;;; Code:

(defvar my/emacs-cache
  (expand-file-name "emacs" (or (getenv "XDG_CACHE_HOME") (expand-file-name "~/.cache")))
  "XDG cache dir for Emacs state.")

(defvar my/emacs-data
  (expand-file-name "emacs" (or (getenv "XDG_DATA_HOME") (expand-file-name "~/.local/share")))
  "XDG data dir for packages and database.")

(defvar my/assets-dir
  (expand-file-name "assets" my/config-directory)
  "Repo assets (sounds, classes, images).")

(defvar my/org-base-dir (expand-file-name "~/Org")
  "Base directory for Org files.")

(defvar my/org-notes-dir (expand-file-name "notes" my/org-base-dir))
(defvar my/org-agenda-dir (expand-file-name "agenda" my/org-base-dir))
(defvar my/org-work-dir (expand-file-name "work" my/org-notes-dir))
(defvar my/org-journal-dir (expand-file-name "journal" my/org-base-dir))
(defvar my/workspace-dir (expand-file-name "~/Workspace"))
(defvar my/library-dir (expand-file-name "~/Library"))

(defvar my/directories
  (append
   (list my/org-base-dir
         (expand-file-name "journal" my/org-base-dir)
         (expand-file-name "journal/personal" my/org-base-dir)
         (expand-file-name "journal/work" my/org-base-dir)
         my/org-agenda-dir
         my/org-notes-dir
         (expand-file-name "notes/blog" my/org-notes-dir)
         (expand-file-name "notes/book" my/org-notes-dir)
         (expand-file-name "notes/personal" my/org-notes-dir)
         my/org-work-dir
         (expand-file-name "notes/games" my/org-notes-dir))
   (list my/library-dir
         my/workspace-dir
         (expand-file-name "Books" my/workspace-dir)
         (expand-file-name "Books/latex" my/workspace-dir)
         (expand-file-name "Books/org" my/workspace-dir)
         (expand-file-name "Blog" my/workspace-dir)
         (expand-file-name "Personal" my/workspace-dir)
         (expand-file-name "Scripts" my/workspace-dir)
         (expand-file-name "Work" my/workspace-dir)
         (expand-file-name "Games" my/workspace-dir)))
  "Directories to create when missing.")

(defun my/create-directories (&optional force)
  "Create `my/directories' when missing (or with FORCE)."
  (interactive "P")
  (dolist (dir my/directories)
    (when (or force (not (file-directory-p dir)))
      (make-directory dir t))))

;;; ### Leader map

(defvar my-leader-map (make-sparse-keymap)
  "Keymap bound to `C-c m' for user-domain bindings.")

(add-to-list 'load-path (expand-file-name "vendor" my/init-directory))
(add-to-list 'load-path (expand-file-name "modules/org/vendor" my/init-directory))
(add-to-list 'load-path (expand-file-name "core" my/init-directory))
(add-to-list 'load-path (expand-file-name "modules" my/init-directory))
(add-to-list 'load-path (expand-file-name "modules/comms" my/init-directory))

(global-set-key (kbd "C-c m") my-leader-map)

(defun my-leader (bindings)
  "Bind BINDINGS (alist of (KEY . COMMAND)) in `my-leader-map'."
  (dolist (binding bindings)
    (define-key my-leader-map (kbd (car binding)) (cdr binding))))

(provide 'my-shared)
;;; shared.el ends here
