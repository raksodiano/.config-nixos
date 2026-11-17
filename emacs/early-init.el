;;; early-init.el -*- lexical-binding: t; -*-

;;; Commentary:
;; Runs before init.el. Clean UI, sane package archives, tuned GC.

;;; Code:

;; No chrome flash.
(menu-bar-mode -1)
(when (fboundp 'tool-bar-mode) (tool-bar-mode -1))
(when (fboundp 'scroll-bar-mode) (scroll-bar-mode -1))

;; All runtime state lives outside the repo.
(defvar my/emacs-data
  (expand-file-name "emacs" (or (getenv "XDG_DATA_HOME") (expand-file-name "~/.local/share")))
  "XDG data dir for state and packages.")
(defvar my/emacs-cache
  (expand-file-name "emacs" (or (getenv "XDG_CACHE_HOME") (expand-file-name "~/.cache")))
  "XDG cache dir for logs, native comp, auto-save.")

(setq user-emacs-directory my/emacs-data
      package-user-dir (expand-file-name "elpa" my/emacs-data)
      package-selected-packages nil)

;; Writable cache first, then the precompiled .eln shipped in the store.
;; Never drop the store entries: that forces a JIT recompile of core libs.
(setq native-comp-eln-load-path
      (cons (expand-file-name "eln-cache" my/emacs-cache)
            (seq-remove (lambda (dir)
                          (string-prefix-p (expand-file-name "~/.config/emacs/") dir))
                        native-comp-eln-load-path)))

;; Every file operation checks these regexps; skip them while init loads.
(defvar my/file-name-handler-alist file-name-handler-alist
  "Handlers saved before init; TRAMP is left out when restoring.")
(setq file-name-handler-alist nil)

;; GNU ELPA + nongnu + MELPA.
(require 'package)
(setq package-archives '(("gnu" . "https://elpa.gnu.org/packages/")
                         ("nongnu" . "https://elpa.nongnu.org/nongnu/")
                         ("melpa" . "https://melpa.org/packages/")))
(package-initialize)

;; Credentials: register ~/.secrets/ as auth-sources.
(setq auth-sources
      (let ((dir (expand-file-name ".secrets" "~")))
        (if (file-directory-p dir)
            (directory-files dir t "^[^.]")
          '("~/.authinfo.gpg"))))

(setq gc-cons-threshold (* 100 1024 1024)
      package-enable-at-startup nil)

(defun my/restore-file-name-handlers ()
  "Restore filename handlers, leaving TRAMP out (enabled on demand)."
  (setq file-name-handler-alist
        (seq-remove (lambda (h)
                      (memq (cdr h) '(tramp-archive-autoload-file-name-handler
                                      tramp-autoload-file-name-handler)))
                    my/file-name-handler-alist)))

(provide 'early-init)
;;; early-init.el ends here
