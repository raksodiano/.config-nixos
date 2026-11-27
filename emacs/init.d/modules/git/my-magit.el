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

(defun my/blamer-magit-blame-sync ()
  "Disable blamer during `magit-blame-mode'; restore it afterwards."
  (if (bound-and-true-p magit-blame-mode)
      (when (bound-and-true-p blamer-mode)
        (blamer-mode -1))
    (when (and (buffer-file-name)
               (derived-mode-p 'prog-mode 'text-mode))
      (blamer-mode 1))))

(use-package blamer
  :ensure t
  :hook (((prog-mode text-mode) . blamer-mode)
         (magit-blame-mode . my/blamer-magit-blame-sync))
  :custom
  (blamer-idle-time 0.4)
  (blamer-min-offset 60)
  (blamer-max-commit-message-length 60)
  (blamer-prettify-time-p t)
  (blamer-author-formatter "  %s ")
  (blamer-datetime-formatter "[%s] ")
  (blamer-commit-formatter "· %s"))

(provide 'my-magit)
;;; my-magit.el ends here
