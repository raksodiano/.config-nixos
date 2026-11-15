;;; org.el -*- lexical-binding: t; -*-

;;; Commentary:
;; Org mode with a simple capture template.

;;; Code:

(use-package org
  :ensure t
  :custom
  (org-startup-indented t)
  (org-log-done 'time)
  (org-directory "~/Org")
  (org-default-notes-file "~/Org/notes.org")
  (org-capture-templates '(("t" "Task" entry
                             (file+headline "~/Org/tasks.org" "Tasks")
                             "* TODO %?\n  %U"))))

(provide 'my-org)
;;; org.el ends here
