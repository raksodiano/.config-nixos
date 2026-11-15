;;; defaults.el -*- lexical-binding: t; -*-

;;; Commentary:
;; Safe editor defaults.

;;; Code:

(global-hl-line-mode 1)
(global-auto-revert-mode 1)
(column-number-mode 1)
(electric-pair-mode 1)
(global-display-line-numbers-mode 1)
(setq display-line-numbers-type 'relative)

(recentf-mode 1)
(savehist-mode 1)
(require 'saveplace)
(save-place-mode 1)

(setq select-enable-clipboard t
      ring-bell-function 'ignore
      inhibit-startup-screen t
      use-short-answers t
      make-backup-files nil)

(setq-default tab-width 2
              indent-tabs-mode nil
              fill-column 100)

(provide 'my-defaults)
;;; defaults.el ends here
