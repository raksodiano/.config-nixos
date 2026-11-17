;;; my-detached.el -*- lexical-binding: t; -*-
;;; my-detached.el --- Background commands (split out)

;;; Code:

;; The `detached' package ships detached-compile/consult/list/dired.
(use-package detached
  :commands (detached-shell-command detached-init)
  :hook (after-init . detached-init)
  :custom
  (detached-notification-function
   #'detached-state-transition-notifications-message)
  (detached-db-directory "~/.cache/emacs/detached")
  (detached-session-directory (temporary-file-directory))
  (detached-init-block-list '(dired-rsync dired))
  :config
  (global-set-key (kbd "M-&") #'detached-shell-command))

(defun my/bind-detached ()
  "Bind the companion commands to the leader."
  (my-leader
   '(("o s" . detached-consult-session)
     ("c c" . detached-compile)
     ("c C" . detached-compile-recompile)
     ("o S" . detached-list-sessions))))

(with-eval-after-load 'detached
  (require 'detached-consult nil t)
  (require 'detached-compile nil t)
  (require 'detached-list nil t)
  (my/bind-detached))

(provide 'my-detached)
;;; my-detached.el ends here
