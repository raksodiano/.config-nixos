;;; my-writing.el -*- lexical-binding: t; -*-
;;; my-writing.el --- Distraction-free prose writing suite  -*- lexical-binding: t; -*-

;;; Commentary:
;; Toolkit around your writing sessions in org/text buffers:
;;   SPC x w  writeroom (fullscreen, centered, no chrome)          (proceder 2)
;;   SPC x o  olivetti centered text at any time                   (proceder 1)
;;   SPC _ t  powerthesaurus on the word at point                  (proceder 5)
;;            + wc-mode word/char counter on every prose buffer    (proceder 3)
;;            + writegood passive-voice / weasel-word highlights   (proceder 4)
;; olivetti lives in org/my-writer.el (it powers o W f / o W s); reusing
;; it here means writers get one consistent body width everywhere.
;; Spelling comes from hunspell; grammar checking is not wired.

;;; Code:

;; writeroom hides the modeline/tabs and maximizes the window; olivetti
;; toggles together with it so entering and leaving writing mode keeps
;; the same centered columns.
(use-package writeroom-mode
  :commands (writeroom-mode)
  :custom
  (writeroom-width 100))
(add-hook 'writeroom-mode-hook #'olivetti-mode)

;; Available from org/my-writer.el; SPC x o toggles it standalone too.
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

;; Fast spell-checking via enchant (hunspell dicts already installed).
(use-package jinx
  :ensure t
  :hook ((text-mode . jinx-mode)
         (prog-mode . jinx-mode))
  :bind (("M-$" . jinx-correct)
         ("C-M-$" . jinx-languages)))

(use-package powerthesaurus
  :commands (powerthesaurus-lookup-dwim))

(my-leader
 '(("x w" . writeroom-mode)
   ("x o" . olivetti-mode)
   ("_ t" . powerthesaurus-lookup-dwim)))

;; Translation/dictionary.
(use-package gt
  :ensure t
  :commands (gt-translate gt-translate-prompt)
  :custom
  (gt-langs '(en es))
  :config
  (setq gt-default-translator
        (gt-translator
         :taker (gt-taker :text 'buffer :pick 'paragraph)
         :engines (list (gt-google-engine :parse (gt-google-parser)))
         :render (gt-buffer-render))))

(use-package emacs-everywhere
  :ensure t
  :commands (emacs-everywhere))

(provide 'my-writing)
;;; my-writing.el ends here
