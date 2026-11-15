;;; pomodoro.el -*- lexical-binding: t; -*-
;;; pomodoro.el --- Org pomodoro timer over org-clock  -*- lexical-binding: t; -*-

;;; Commentary:
;; SPC n p pomodoro; SPC n P kills. Sounds via aplay; org-alert notifies too.

;;; Code:

;; Upstream is broken since 2026-11-06 (PR #105: nested defcustom in docstring).
;; Pin to the last good commit.
(use-package org-pomodoro
  :straight (org-pomodoro :type git :host github :repo "lolownia/org-pomodoro"
                          :files ("org-pomodoro.el" "org-pomodoro-pidgin.el")
                          :commit "e6d9b8fc24cfa06315c24f11390a3778f060523a")
  :after org
  :custom
  (org-pomodoro-length 25)
  (org-pomodoro-long-break-frequency 4)
  (org-pomodoro-ask-upon-killing t)
  :config
  (my-leader
   '(("n p" . org-pomodoro)
     ("n P" . org-pomodoro-kill))))

(provide 'my-org-pomodoro)
;;; pomodoro.el ends here
