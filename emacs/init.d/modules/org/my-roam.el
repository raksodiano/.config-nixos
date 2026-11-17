;;; my-roam.el -*- lexical-binding: t; -*-
;;; my-roam.el --- Org Roam (split out)

;;; Code:

(my/create-directories)

(use-package org-roam
  :ensure t
  :custom
  (org-roam-directory my/org-notes-dir)
  (org-roam-db-location (expand-file-name "org-roam.db" my/emacs-cache))
  (org-roam-completion-everywhere t)
  :config
  (org-roam-db-autosync-mode 1))

(my-leader
 '(("n r f" . org-roam-node-find)
   ("n r i" . org-roam-node-insert)
   ("n r c" . org-roam-capture)
   ("n r l" . org-roam-buffer-toggle)))

(provide 'my-org-roam)
;;; my-roam.el ends here
