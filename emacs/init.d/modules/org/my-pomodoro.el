;;; my-pomodoro.el -*- lexical-binding: t; -*-
;;; my-pomodoro.el --- Org pomodoro timer over org-clock  -*- lexical-binding: t; -*-

;;; Commentary:
;; C-c m n p: pomodoro on the current entry (inactive clock). C-c m n P: kill.
;; Sounds via `aplay'; with org-alert, desktop notifications.

;;; Code:

;; Vendored; MELPA/ELPA build is broken upstream. Load vendor only.
(add-to-list 'load-path (expand-file-name "org/vendor" my/init-directory))
(use-package org-pomodoro
  :ensure nil
  :after org
  :demand t
  :custom
  (org-pomodoro-length 25)
  (org-pomodoro-long-break-frequency 4)
  (org-pomodoro-ask-upon-killing t)
  (org-pomodoro-play-sounds nil)
  :config
  (my-leader
   '(("n p" . org-pomodoro)
     ("n P" . org-pomodoro-kill))))

(provide 'my-org-pomodoro)
;;; my-pomodoro.el ends here
