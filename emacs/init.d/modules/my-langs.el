;;; my-langs.el -*- lexical-binding: t; -*-
;;; my-langs.el --- eglot: Language Server Protocol, built into Emacs 30+

;;; Code:

(use-package envrc
  :ensure t
  :hook (after-init . envrc-global-mode))

;; Format on save; uses black/prettier/etc. already installed in Nix.
(use-package apheleia
  :ensure t
  :config
  (apheleia-global-mode +1))

(use-package eglot
  :ensure nil ;; built-in
  :hook ((python-mode . eglot-ensure)
         (python-ts-mode . eglot-ensure)
         (js-mode . eglot-ensure)
         (js-ts-mode . eglot-ensure)
         (typescript-mode . eglot-ensure)
         (typescript-ts-mode . eglot-ensure)
         (tsx-ts-mode . eglot-ensure)
         (web-mode . eglot-ensure)
         (sh-mode . eglot-ensure)
         (bash-ts-mode . eglot-ensure)
         (c-mode . eglot-ensure)
         (c++-mode . eglot-ensure)
         (rust-mode . eglot-ensure)
         (rust-ts-mode . eglot-ensure)
         (go-mode . eglot-ensure)
         (go-ts-mode . eglot-ensure)
         (yaml-mode . eglot-ensure)
         (yaml-ts-mode . eglot-ensure)
         (json-mode . eglot-ensure)
         (json-ts-mode . eglot-ensure)
         (html-ts-mode . eglot-ensure)
         (css-ts-mode . eglot-ensure)
         (nix-mode . eglot-ensure)
         (nix-ts-mode . eglot-ensure))
  :init
  (setq eglot-confirm-server-edits '((eglot-rename . nil)
                                     (eglot-code-actions . t)))
  :custom
  (eglot-autoshutdown t)            ;; stop server with last buffer
  (eglot-events-buffer-size 0)      ;; no event log by default
  (eglot-extend-to-xref t)          ;; xref uses eglot when active
  (eglot-inlay-hints-mode t))

;;; ### Leader bindings

;; Markdown: only when the Nix-provided server exists.
(when (executable-find "marksman")
  (add-hook 'markdown-mode-hook #'eglot-ensure))

(my-leader
 '(("l d" . eglot-find-declaration)
   ("l r" . eglot-rename)
   ("l a" . eglot-code-actions)
   ("l i" . eglot-inlay-hints-mode)
   ("l s" . eglot-show-workspace-config)))

;; Offline API docs (M-x devdocs-install to download).
(use-package devdocs
  :ensure t
  :bind (("C-h D" . devdocs-lookup))
  :config
  (add-hook 'python-mode-hook (lambda () (setq-local devdocs-current-docs '("python~3.12"))))
  (add-hook 'js-ts-mode-hook (lambda () (setq-local devdocs-current-docs '("javascript"))))
  (add-hook 'typescript-ts-mode-hook (lambda () (setq-local devdocs-current-docs '("typescript"))))
  (add-hook 'go-ts-mode-hook (lambda () (setq-local devdocs-current-docs '("go"))))
  (add-hook 'rust-ts-mode-hook (lambda () (setq-local devdocs-current-docs '("rust")))))

;; Eglot booster: faster LSP JSON communication (needs emacs-lsp-booster in Nix).
(when (and (locate-library "eglot-booster")
           (executable-find "emacs-lsp-booster"))
  (use-package eglot-booster
    :ensure nil
    :after eglot
    :config
    (eglot-booster-mode 1)))

;; Per-project compile/test targets.
(when (locate-library "compile-multi")
  (use-package compile-multi
    :ensure nil
    :after project
    :config
    (setq compile-multi-default-directory #'project-root)))

(use-package deadgrep
  :ensure t
  :commands (deadgrep)
  :bind (("C-c s g" . deadgrep)))

(provide 'my-langs)
;;; my-langs.el ends here
