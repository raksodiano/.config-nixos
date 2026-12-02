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

(defun my/blamer-git-buffer-p ()
  "Return non-nil when the current buffer visits a Git-tracked file."
  (and buffer-file-name
       (eq (vc-backend buffer-file-name) 'Git)))

(defun my/blamer-magit-blame-sync ()
  "Disable blamer during `magit-blame-mode'; restore it afterwards."
  (if (bound-and-true-p magit-blame-mode)
      (when (bound-and-true-p blamer-mode)
        (blamer-mode -1))
    (when (and (my/blamer-git-buffer-p)
               (derived-mode-p 'prog-mode 'text-mode))
      (blamer-mode 1))))

(use-package blamer
  :ensure t
  :hook ((prog-mode . (lambda () (when (my/blamer-git-buffer-p) (blamer-mode 1))))
         (text-mode . (lambda () (when (my/blamer-git-buffer-p) (blamer-mode 1))))
         (magit-blame-mode . my/blamer-magit-blame-sync))
  :custom
  (blamer-idle-time 2.0)
  (blamer-min-offset 70)
  (blamer-max-commit-message-length 60)
  (blamer-prettify-time-p t)
  (blamer-author-formatter "  %s ")
  (blamer-datetime-formatter "[%s] ")
  (blamer-commit-formatter "· %s"))

;; Browse file history commit by commit.
(use-package git-timemachine
  :ensure t
  :commands (git-timemachine))

;; Copy remote links for current file/line.
(use-package git-link
  :ensure t
  :commands (git-link git-link-commit git-link-homepage)
  :custom
  (git-link-open-in-browser nil)
  :init
  (my-leader
   '(("g l" . git-link)
     ("g L" . git-link-commit))))

;; Org links to Magit buffers and commits.
(use-package orgit
  :ensure t
  :after (org magit))

;;; ### Merge conflicts

(defun my/smerge-try-enable ()
  "Enable smerge-mode when conflict markers are present."
  (save-excursion
    (goto-char (point-min))
    (when (re-search-forward "^<<<<<<< " nil t)
      (smerge-mode 1))))

(add-hook 'find-file-hook #'my/smerge-try-enable t)
(add-hook 'after-revert-hook #'my/smerge-try-enable t)

(provide 'my-magit)
;;; my-magit.el ends here
