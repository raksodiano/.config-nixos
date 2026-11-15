;;; languagetool.el -*- lexical-binding: t; -*-
;;; languagetool.el --- Grammar and style checking with LanguageTool  -*- lexical-binding: t; -*-

;;; Commentary:
;; Complements hunspell (editing.el): grammar, style, punctuation.
;; Uses the public API by default (no Java). For a private server: set
;; `flymake-languagetool-server-jar' to a local languagetool-server.jar
;; and drop the `flymake-languagetool-url' line.

;;; Code:

;; Not on MELPA; fetched from GitHub inline.
(use-package flymake-languagetool
  :straight (flymake-languagetool :type git :host github :repo "emacs-languagetool/flymake-languagetool"
                                  :files ("*.el"))
  ;; text-mode covers org and markdown (both derive from it); AUCTeX
  ;; needs its own `LaTeX-mode' hook.
  :hook ((text-mode . flymake-languagetool-load)
         (LaTeX-mode . flymake-languagetool-load))
  :custom
  ;; Remote public API by default: free, no Java required.
  (flymake-languagetool-server-jar nil)
  (flymake-languagetool-url "https://api.languagetool.org")
  ;; Spelling stays in hunspell; LanguageTool only for grammar/style.
  (flymake-languagetool-check-spelling nil)
  (flymake-languagetool-use-categories t)
  ;; Must match the default hunspell dictionary so both checkers agree
  ;; on the language (my/ispell-toggle-dictionary keeps it in sync).
  (flymake-languagetool-language "en-US")
  :config
  ;; The whitespace rule is noisy in org buffers.
  (push "WHITESPACE_RULE" flymake-languagetool-disabled-rules)
  ;; Apply suggestions from the dashboard of diagnostics.
  (my-leader
   '(("c l" . flymake-languagetool-correct-dwim))))

(provide 'my-languagetool)
;;; languagetool.el ends here
