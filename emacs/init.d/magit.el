;;; magit.el -*- lexical-binding: t; -*-

;;; Commentary:
;; Magit with C-c g.

;;; Code:

(use-package magit
  :ensure t
  :bind ("C-c g" . magit-status))

(provide 'my-magit)
;;; magit.el ends here
