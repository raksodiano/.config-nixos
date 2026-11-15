;;; writing.el -*- lexical-binding: t; -*-
;;; writing.el --- Distraction-free prose writing suite  -*- lexical-binding: t; -*-

;;; Commentary:
;; Prose toolkit: writeroom (SPC x w), olivetti (SPC x o), powerthesaurus,
;; wc-mode, writegood. Grammar/spelling live in languagetool.el and editing.el.

;;; Code:

;; writeroom hides the modeline/tabs and maximizes the window; olivetti
;; toggles together with it so entering and leaving writing mode keeps
;; the same centered columns.
(use-package writeroom-mode
  :commands (writeroom-mode)
  :custom
  (writeroom-width 100))
(add-hook 'writeroom-mode-hook #'olivetti-mode)

;; Available from org/writer.el; SPC x o toggles it standalone too.
(use-package olivetti
  :commands (olivetti-mode))

(use-package wc-mode
  :commands (wc-mode)
  :custom
  (wc-modeline-format "[%Ww %Cc]"))
(add-hook 'text-mode-hook #'wc-mode)

(use-package writegood-mode
  :commands (writegood-mode))
(add-hook 'text-mode-hook #'writegood-mode)

(use-package powerthesaurus
  :commands (powerthesaurus-lookup-dwim))

(my-leader
 '(("x w" . writeroom-mode)
   ("x o" . olivetti-mode)
   ("_ t" . powerthesaurus-lookup-dwim)))

(provide 'my-writing)
;;; writing.el ends here
