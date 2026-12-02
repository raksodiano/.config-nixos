;;; my-defaults.el -*- lexical-binding: t; -*-

;;; Commentary:
;; Safe editor defaults.

;;; Code:

(global-hl-line-mode 1)
(global-auto-revert-mode 1)
(setq global-auto-revert-non-file-buffers t
      auto-revert-verbose nil)
(column-number-mode 1)
;; smartparens handles pairs; keep electric-pair-mode off.
(electric-pair-mode -1)
(global-display-line-numbers-mode 1)
(setq display-line-numbers-type 'relative)

;; gcmh resets GC after startup for smoother idle performance.
(use-package gcmh
  :ensure t
  :hook (emacs-startup . gcmh-mode))

(setq recentf-max-saved-items 200
      recentf-exclude '("/tmp/" "/ssh:" "/sudo:" "recentf" "COMMIT_EDITMSG"
                        "\\.elc\\'" "/nix/store/" "\\.git/"))
(recentf-mode 1)
(savehist-mode 1)
(require 'saveplace)
(setq save-place-forget-unreadable-files t)
(save-place-mode 1)

;; Bigger reads from subprocesses: eglot, vterm, consult-ripgrep.
(setq read-process-output-max (* 1024 1024)
      process-adaptive-read-buffering nil)

(setq select-enable-clipboard t
      save-interprogram-paste-before-kill t
      ring-bell-function 'ignore
      inhibit-startup-screen t
      use-short-answers t
      make-backup-files nil
      next-error-message-highlight t
      isearch-lazy-count t)

(require 'uniquify)
(setq uniquify-buffer-name-style 'forward
      help-window-select t
      kill-do-not-save-duplicates t
      switch-to-buffer-obey-display-actions t)

(setq-default tab-width 2
              indent-tabs-mode nil
              fill-column 100)

;;; ### Remote files

;; TRAMP handlers stay off at startup; enable them for the session.
(defun my/tramp-enable ()
  "Enable TRAMP remote file handlers."
  (interactive)
  (require 'tramp)
  (tramp-register-file-name-handlers)
  (tramp-register-archive-autoload-file-name-handler))

(defun my/tramp-maybe-enable-a (orig filename &rest args)
  "Enable TRAMP before opening a remote-looking FILENAME."
  (when (and (stringp filename)
             (string-match-p "\\`/\\(?:-\\|[^/:|]\\{2,\\}\\):" filename))
    (my/tramp-enable))
  (apply orig filename args))

;; Checked only when opening files, not on every file operation.
(dolist (fn '(find-file-noselect dired))
  (advice-add fn :around #'my/tramp-maybe-enable-a))

(provide 'my-defaults)
;;; my-defaults.el ends here
