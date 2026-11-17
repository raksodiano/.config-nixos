;;; my-super-agenda.el -*- lexical-binding: t; -*-
;;; my-super-agenda.el --- Grouped agenda views  -*- lexical-binding: t; -*-

;;; Commentary:
;; Grouped agenda view using the todo keywords from org/my-org.el.

;;; Code:

(use-package org-super-agenda
  :ensure t
  :after org-agenda
  :custom
  (org-super-agenda-groups
   '((:name "En curso"
            :todo "NEXT")
     (:name "Vencidas"
            :and (:deadline past :not (:todo "DONE")))
     (:name "Para hoy"
            :and (:scheduled today :not (:todo "DONE")))
     (:name "Bloqueadas"
            :todo "WAIT")
     (:name "Proyectos"
            :todo "PROJ")
     (:name "Ideas"
            :todo "IDEA")
     (:name "Eventos"
            :todo "EVENT")
     (:name "Pendientes"
            :todo "TODO")
     (:discard (:anything t))))
  :config
  (org-super-agenda-mode +1))

(provide 'my-org-super-agenda)
;;; my-super-agenda.el ends here
