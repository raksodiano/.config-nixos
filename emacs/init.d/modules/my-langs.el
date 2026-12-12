;;; my-langs.el -*- lexical-binding: t; -*-
;;; my-langs.el --- eglot: Language Server Protocol, built into Emacs 30+

;;; Code:

;; Prefer built-in eglot (Emacs 31). The external ELPA copy is pulled as a
;; dependency (e.g. consult-eglot) and conflicts via obsolete defvaraliases.
(setq load-path
      (let (out)
        (dolist (p load-path (nreverse out))
          (unless (string-match-p "/elpa/eglot-[0-9]" p)
            (push p out)))))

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
         (nix-ts-mode . eglot-ensure)
         (eglot-managed-mode . (lambda ()
                                 (when (eglot-current-server)
                                   (eglot-inlay-hints-mode 1)))))
  :init
  (setq eglot-confirm-server-edits '((eglot-rename . nil)
                                     (eglot-code-actions . t)))
  :custom
  (eglot-autoshutdown t)            ;; stop server with last buffer
  (eglot-events-buffer-size 0)      ;; no event log by default
  (eglot-extend-to-xref t)          ;; xref uses eglot when active
  (eglot-report-progress nil))      ;; less minibuffer noise

;; Popup de documentación al detener el cursor sobre símbolo.
(use-package eldoc-box
  :ensure t
  :hook (eglot-managed-mode . (lambda ()
                                (when (eglot-current-server)
                                  (eldoc-box-hover-mode 1)))))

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

;; Consult integration for Eglot symbols and actions.
(use-package consult-eglot
  :ensure t
  :after (consult eglot)
  :bind (:map eglot-mode-map
              ("C-c l s" . consult-eglot-symbols)))

;; Inline Flymake diagnostics at point.
(use-package flymake-popon
  :ensure t
  :hook (flymake-mode . flymake-popon-mode)
  :custom
  (flymake-popon-delay 0.5))

;; Respect .editorconfig files in projects.
(use-package editorconfig
  :ensure t
  :config
  (editorconfig-mode 1))

;; DAP debugger. Adapters installed via Nix where available.
(use-package dape
  :ensure t
  :commands (dape dape-breakpoint-toggle)
  :hook
  ((kill-emacs . dape-breakpoint-save)
   (after-init . dape-breakpoint-load))
  :custom
  (dape-buffer-window-arrangement 'right)
  (dape-default-breakpoints-file (expand-file-name "dape/breakpoints" my/emacs-data))
  (dape-adapter-dir (expand-file-name "dape/adapters" my/emacs-data))
  (dape-cwd-function (lambda ()
                       (or (when-let ((project (project-current)))
                             (project-root project))
                           default-directory)))
  :config
  (make-directory (expand-file-name "dape" my/emacs-data) t)
  (dape-breakpoint-global-mode 1)
  ;; Lisp: use built-in Edebug instead of DAP.
  (add-hook 'dape-start-hook (lambda () (save-some-buffers t t)))
  (when (fboundp 'dape-tooltip-mode)
    (dape-tooltip-mode 1)))

;; Repeat stepping keys after a dape command.
(use-package repeat
  :ensure nil
  :config
  (repeat-mode 1))

(with-eval-after-load 'dape
  ;; Python (debugpy)
  (add-to-list 'dape-configs
               `(debugpy-python
                 modes (python-mode python-ts-mode)
                 command "python3"
                 command-args ("-m" "debugpy.adapter")
                 :type "executable"
                 :request "launch"
                 :cwd dape-cwd-fn
                 :program dape-find-file-buffer-default))
  ;; Go (delve)
  (add-to-list 'dape-configs
               `(delve-go
                 modes (go-mode go-ts-mode)
                 command "dlv"
                 command-args ("dap" "--listen" "127.0.0.1:55878")
                 command-cwd dape-cwd-fn
                 host "127.0.0.1"
                 port 55878
                 :type "go"
                 :request "launch"
                 :mode "debug"
                 :cwd dape-cwd-fn
                 :program dape-cwd-fn))
  ;; Rust/C/C++ (lldb-dap)
  (add-to-list 'dape-configs
               `(lldb-dap-rust
                 modes (rust-mode rust-ts-mode c-mode c++-mode)
                 command "lldb-dap"
                 command-args ("--port" :autoport)
                 port :autoport
                 :type "lldb"
                 :request "launch"
                 :cwd dape-cwd-fn
                 :program dape-find-file))
  ;; JS/TS (vscode-js-debug)
  (add-to-list 'dape-configs
               `(js-debug-node
                 modes (js-mode js-ts-mode typescript-mode typescript-ts-mode tsx-ts-mode)
                 command "js-debug"
                 command-args (:autoport)
                 port :autoport
                 :type "pwa-node"
                 :request "launch"
                 :cwd dape-cwd-fn
                 :program dape-find-file-buffer-default))
  ;; PHP (Xdebug/vscode-php-debug)
  (add-to-list 'dape-configs
               `(php-xdebug
                 modes (php-mode php-ts-mode)
                 command "node"
                 command-args ,(list (or (seq-some
                                          (lambda (p)
                                            (let ((f (expand-file-name p)))
                                              (when (file-exists-p f) f)))
                                          '("/run/current-system/sw/share/vscode/extensions/xdebug.php-debug/out/phpDebug.js"
                                            "~/.nix-profile/share/vscode/extensions/xdebug.php-debug/out/phpDebug.js"
                                            "~/.local/state/nix/profile/share/vscode/extensions/xdebug.php-debug/out/phpDebug.js"))
                                         (expand-file-name "php-debug/extension/out/phpDebug.js" dape-adapter-dir)))
                 :type "php"
                 :request "launch"
                 :cwd dape-cwd-fn
                 :program dape-find-file-buffer-default
                 :port 9003)))

(my-leader
 '(("D b" . dape-breakpoint-toggle)
   ("D d" . dape)
   ("D n" . dape-next)
   ("D c" . dape-continue)
   ("D q" . dape-quit)))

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
