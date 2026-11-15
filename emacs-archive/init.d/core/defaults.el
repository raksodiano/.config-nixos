;;; my-defaults.el -*- lexical-binding: t; -*-
;;; my-defaults.el --- Encoding, performance & general behaviour

;;; Commentary:
;; No package deps, loaded first. Ported from Doom's config.el.

;;; Code:

;;; ### Encoding

(prefer-coding-system 'utf-8-unix)
(set-default-coding-systems 'utf-8-unix)
(setq-default buffer-file-coding-system 'utf-8-unix)
(setq highlight-escape-sequences nil)

;;; ### General behaviour

;; Recycle bin instead of hard deletes.
(setq delete-by-moving-to-trash t)
(setq use-short-answers t)

;; Trailing whitespace and whitespace-mode are Doom UI defaults; the user
;; keeps both off globally.
(add-hook 'after-change-major-mode-hook
          (lambda ()
            (when (boundp 'show-trailing-whitespace)
              (setq show-trailing-whitespace nil))
            (when (boundp 'whitespace-mode)
              (whitespace-mode -1))))

;;; ### Performance

(setq gc-cons-threshold (* 16 1024 1024))
(setq read-process-output-max (* 4 1024 1024))
(setq comp-deferred-compilation t)
(setq comp-async-jobs-number 8)

(defun my-restore-gc-threshold ()
  "Relax the GC threshold once startup is over."
  (setq gc-cons-threshold (* 64 1024 1024)))

(add-hook 'emacs-startup-hook #'my-restore-gc-threshold)

;; gcmh owns the GC after startup (see early-init thresholds); read-process is already 4MB.
(use-package gcmh
  :hook (emacs-startup . gcmh-mode))

;;; ### Frames and windows

(setq frame-inhibit-implied-resize t)
(setq focus-follows-mouse nil)

;; Maximized on startup (Doom had the same via default-frame-alist).
(add-to-list 'default-frame-alist '(fullscreen . maximized))

;; Undecorated (frameless) frames.
(add-to-list 'default-frame-alist '(undecorated . t))

;;; ### Directory scaffolding

;; Paths ported from Doom's config.el.

(defvar +my/org-base-dir (expand-file-name "~/Org")
  "Base directory for Org files.")

(defvar +my/org-notes-dir (expand-file-name "notes" +my/org-base-dir)
  "Directory for Org notes.")

(defvar +my/org-agenda-dir (expand-file-name "agenda" +my/org-base-dir)
  "Directory for Org agenda files.")

(defvar +my/org-work-dir (expand-file-name "work" +my/org-notes-dir)
  "Directory for work-related notes.")

(defvar +my/org-journal-dir (expand-file-name "journal" +my/org-base-dir)
  "Directory for Org journal.")

(defvar +my/workspace-dir (expand-file-name "~/Workspace")
  "Workspace base directory.")

(defvar +my/library-dir (expand-file-name "~/Library")
  "Library base directory.")

(defvar my/directories
      (append
       (list +my/org-base-dir
             (expand-file-name "journal" +my/org-base-dir)
             (expand-file-name "journal/personal" +my/org-base-dir)
             (expand-file-name "journal/work" +my/org-base-dir)
             +my/org-agenda-dir
             +my/org-notes-dir
             (expand-file-name "notes/blog" +my/org-notes-dir)
             (expand-file-name "notes/book" +my/org-notes-dir)
             (expand-file-name "notes/personal" +my/org-notes-dir)
             +my/org-work-dir
             (expand-file-name "notes/games" +my/org-notes-dir))
       (list +my/library-dir
             +my/workspace-dir
             (expand-file-name "Books" +my/workspace-dir)
             (expand-file-name "Books/latex" +my/workspace-dir)
             (expand-file-name "Books/org" +my/workspace-dir)
             (expand-file-name "Blog" +my/workspace-dir)
             (expand-file-name "Personal" +my/workspace-dir)
             (expand-file-name "Scripts" +my/workspace-dir)
             (expand-file-name "Work" +my/workspace-dir)
             (expand-file-name "Games" +my/workspace-dir)))
  "List of directories created on demand by `my/create-directories'.")

(defun my/create-directories (&optional force)
  "Create configured directories. With FORCE, recreate even if they exist."
  (interactive "P")
  (dolist (directory my/directories)
    (when (or force (not (file-directory-p directory)))
      (make-directory directory t)
      (message "Created directory: %s" directory))))

;;; ### Warnings

;; Suppress missing-lexbind-cookie warnings from old packages (org-alert).
;; Both lists: log types stop *Warnings*, types stop the echo area.
(require 'warnings)
(add-to-list 'warning-suppress-types '(files missing-lexbind-cookie))
(add-to-list 'warning-suppress-log-types '(files missing-lexbind-cookie))

;;; ### Dictionary

;; Ported from Doom's config.el.

(defun my/change-ispell-dictionary (lang)
  "Change the Flyspell dictionary to LANG."
  (interactive "sLanguage (e.g., es_ES or en_US): ")
  (setq ispell-dictionary lang)
  (ispell-change-dictionary lang)
  (message "Dictionary changed to %s" lang))

;; flyspell-lazy moved out in Emacs 31; configured per mode in editing.el.

(provide 'my-defaults)
;;; my-defaults.el ends here