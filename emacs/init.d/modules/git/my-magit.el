;;; my-magit.el -*- lexical-binding: t; -*-

;;; Commentary:
;; Magit with C-c g.

;;; Code:

(use-package magit
  :ensure t
  :config
  (add-to-list 'display-buffer-alist
               '("\\*Magit-transient\\*" . (display-buffer-below-selected
                                           (window-height . 0.35))))
  :bind ("C-c g" . magit-status))

(use-package magit-delta
  :ensure t
  :after magit
  :config
  (add-hook 'magit-diff-mode-hook #'magit-delta-mode))

;; PRs/issues from Magit (needs forge auth in ~/.authinfo.gpg or gh).
(use-package forge
  :ensure t
  :after magit)

(provide 'my-magit)
;;; my-magit.el ends here
