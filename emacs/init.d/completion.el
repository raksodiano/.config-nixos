;;; completion.el -*- lexical-binding: t; -*-

;;; Commentary:
;; Minibuffer completion: vertico + orderless + marginalia + consult.

;;; Code:

(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides '((file (styles basic partial-completion)))))

(use-package vertico
  :ensure t
  :init (vertico-mode 1)
  :custom
  (vertico-count 17)
  (vertico-cycle t))

(use-package marginalia
  :ensure t
  :init (marginalia-mode 1))

(use-package consult
  :ensure t
  :bind (("C-c b" . consult-buffer)
         ("C-c l" . consult-line)))

(provide 'my-completion)
;;; completion.el ends here
