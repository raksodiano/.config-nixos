;;; my-editing.el -*- lexical-binding: t; -*-
;;; my-editing.el --- Editing, snippets & formatting

;;; Commentary:
;; Ported from Doom's :editor, tree-sitter, LaTeX/Markdown/Web/KDL.
;; Format-on-save reimplemented locally.

;;; Code:

;;; ### Snippets

;; Doom's snippets module.
;; NOTE: in :config, not :custom — quoted dotted pairs break Emacs 31.1.
(use-package yasnippet
  :init
  (yas-global-mode 1)
  :config
  (setq yas-snippet-bases
        `((user . ,(expand-file-name "snippets" my/config-dir)))
        yas-key-bindings '(("," . yas-expand-key))))

;; yasnippet-snippets registers its snippets through an autoloaded entry
;; point; the old yas-load-snippets function no longer exists.
(use-package yasnippet-snippets
  :config
  (yasnippet-snippets-initialize))

;;; ### Multiple cursors

(use-package multiple-cursors
  :bind-keymap (("C-c m" . multiple-cursors-map)))

;;; ### Electric pairs and indentation

(use-package smartparens
  ;; NOTE: removed hooks; these are the only customisable ones left.
  :custom
  (smartparens-enabled-hook nil)
  (smartparens-disabled-hook nil)
  :config
  (smartparens-mode 1))

;; paredit is a separate package, not built in.
(use-package paredit
  :hook ((emacs-lisp-mode lisp-mode scheme-mode lisp-data-mode) . paredit-mode))

;; Doom's electric: keyword-aware electric indentation.
(electric-indent-mode 1)

;;; ### Formatting on save

;; Replaces Doom's (format +onsave) and the +format-on-save-enabled-modes
;; list that lived in lisp/lsp.el.

(defvar my/format-on-save-modes
  '(python-mode js-mode typescript-mode c-mode c++-mode
    sh-mode json-mode yaml-mode)
  "Modes whose buffers are formatted before saving.")

(defgroup my-editing nil
  "Editing helpers."
  :group 'convenience)

(defcustom my/black-args '("-q")
  "Command-line arguments passed to black."
  :type '(repeat string)
  :group 'my-editing)

(defun my-buffer-formatter ()
  "Return the formatter command for the current buffer, or nil."
  (cond
   ((derived-mode-p 'python-mode)
    (when (executable-find "black") (cons "black" my/black-args)))
   ((derived-mode-p '(js-mode typescript-mode))
    (when (executable-find "prettier") (list "prettier" "--write")))
   ((derived-mode-p 'json-mode)
    (when (executable-find "python") (list "python" "-m" "json.tool")))
   ((derived-mode-p 'sh-mode)
    (when (executable-find "shfmt") (list "shfmt" "-i=2" "-w")))
   (t nil)))

(defun my-format-on-save ()
  "Format the current buffer with its formatter, if one is available."
  (interactive)
  (let ((command (my-buffer-formatter))
        (file (or (buffer-file-name) (buffer-name))))
    (when (and command (file-exists-p file))
      (save-buffer)
      (apply #'call-process command nil nil nil file)
      (revert-buffer t t t)
      (set-buffer-modified-p nil))))

(add-hook 'before-save-hook #'my-format-on-save nil t)

;;; ### Tree-sitter

;; Doom's tree-sitter module plus treesit-auto from packages.el.
(use-package treesit-auto
  :config
  (setq treesit-auto-install t
        treesit-font-lock-level 4))

;; Folding for languages without native support, ported from config.el.
(add-hook 'sh-mode-hook #'outline-minor-mode)
(add-hook 'markdown-mode-hook #'outline-minor-mode)
(setq hs-isearch-open t)

;;; ### Language modes not shipped as Doom modules

;; dotenv-mode, ported from config.el (the regex is fixed: the original
;; pattern had a literal quote that could never match).
(use-package dotenv-mode
  :mode (("\\.env\\.?.*\\'" . dotenv-mode)))

(use-package kdl-mode
  :mode ("\\.kdl\\'" . kdl-mode))

(use-package web-mode
  :mode (("\\.html?\\'" . web-mode)
         ("\\.css\\'" . web-mode)
         ("\\.s?jsx?\\'" . web-mode)))

;; Derived from web-mode so eglot assigns the right server per file type.
(require 'web-mode)
(define-derived-mode astro-mode web-mode "Astro"
  "Web mode for .astro files.")
(define-derived-mode svelte-mode web-mode "Svelte"
  "Web mode for .svelte files.")
(dolist (mapping '(("\\.astro\\'" . astro-mode)
                    ("\\.svelte\\'" . svelte-mode)))
  (add-to-list 'auto-mode-alist mapping))

;; TypeScript / TSX open in the built-in tree-sitter modes (grammars come
;; from my/treesit-language-sources, installed with SPC l t i).
(add-to-list 'auto-mode-alist '("\\.ts\\'" . typescript-ts-mode))
(add-to-list 'auto-mode-alist '("\\.mts\\'" . typescript-ts-mode))
(add-to-list 'auto-mode-alist '("\\.cts\\'" . typescript-ts-mode))
(add-to-list 'auto-mode-alist '("\\.tsx\\'" . tsx-ts-mode))

;; Vue single-file components (LSP via volar, installed with SPC l i).
(use-package vue-mode
  :mode ("\\.vue\\'" . vue-mode))

;; PHP (LSP via intelephense, installed with SPC l i).
(use-package php-mode
  :mode ("\\.php\\'" . php-mode))

;; docker-compose files as YAML, ported from config.el.
(add-to-list 'auto-mode-alist
             '("docker-compose[.-]?\\(yml\\|yaml\\)\\'" . yaml-mode))

(use-package markdown-mode
  :mode ("\\.md\\'" . markdown-mode)
  :config
  (setq markdown-command "pandoc"))

;; Comfortable preview keys under the SPC m prefix (SPC m m stays music).
(my-leader
 '(("m p" . markdown-live-preview-mode)
   ("m v" . markdown-view-mode)
   ("m e" . markdown-export)))

;;; ### Tree-sitter grammars to install

;; Ported from +my/treesit-grammars-to-install in lisp/lsp.el, trimmed to
;; the languages kept after the :lang pruning.
(defvar my/treesit-grammars-to-install
  '(python javascript typescript go rust json yaml markdown html css toml)
  "List of tree-sitter grammars to install.")

(defun my/install-all-treesit-grammars ()
  "Install every grammar in `my/treesit-grammars-to-install'."
  (interactive)
  (message "Installing tree-sitter grammars...")
  (dolist (lang my/treesit-grammars-to-install)
    (treesit-install-language-grammar lang))
  (message "Tree-sitter grammar installation started."))

(defun my/list-treesit-grammars ()
  "Show the status of the configured tree-sitter grammars."
  (interactive)
  (let ((buffer (get-buffer-create "*Tree-sitter Grammars*")))
    (with-current-buffer buffer
      (erase-buffer)
      (insert "Configured grammars:\n\n")
      (dolist (lang my/treesit-grammars-to-install)
        (insert (format "  - %s\n" lang)))
      (insert "\nInstallation status:\n\n")
      (dolist (lang my/treesit-grammars-to-install)
        (insert (format "[%s] %s\n"
                        (if (treesit-language-available-p lang) "x" "-")
                        lang))))
    (pop-to-buffer buffer)))

;;; ### Spell checking (hunspell)

;; The dictionaries are en_US and es; flyspell reports a missing dictionary in
;; every text buffer, so only turn it on when hunspell has one.
(defvar my/hunspell-available 'unknown
  "Whether hunspell has dictionaries; nil, t, or `unknown' until probed.")

(defun my/hunspell-available-p ()
  "Return non-nil when hunspell is installed with at least one dictionary."
  (when (eq my/hunspell-available 'unknown)
    (setq my/hunspell-available
          (condition-case nil
              (progn
                (require 'ispell)
                (and (executable-find ispell-program-name)
                     (ispell-find-hunspell-dictionaries)
                     t))
            (error nil))))
  my/hunspell-available)

(defun my/flyspell-maybe-enable ()
  "Enable `flyspell-mode' when a dictionary is available."
  (when (my/hunspell-available-p) (flyspell-mode 1)))

(defun my/flyspell-prog-maybe-enable ()
  "Enable `flyspell-prog-mode' when a dictionary is available."
  (when (my/hunspell-available-p)
    (condition-case nil
        (flyspell-prog-mode)
      (error nil))))

(use-package flyspell
  :hook ((text-mode . my/flyspell-maybe-enable)
         (prog-mode . my/flyspell-prog-maybe-enable))
  :custom
  (ispell-program-name "hunspell")
  (ispell-dictionary "en_US"))

(defun my/ispell-toggle-dictionary ()
  "Toggle the spell-check dictionary between en_US and es."
  (interactive)
  ;; Read the global dict; a stale buffer-local one would loop forever.
  (let ((new (if (equal ispell-dictionary "es") "en_US" "es")))
    ;; Global default; kills the ispell process so the next check uses it.
    (ispell-change-dictionary new t)
    ;; Make buffers carrying a stale buffer-local dictionary follow the
    ;; new global one.
    (dolist (buf (buffer-list))
      (with-current-buffer buf
        (when (local-variable-p 'ispell-local-dictionary)
          (kill-local-variable 'ispell-local-dictionary))))
    ;; Rescan the current buffer so stale wrong-word highlights are
    ;; replaced by checks against the new dictionary right away.
    (when (and (boundp 'flyspell-mode) flyspell-mode)
      (flyspell-buffer))
    ;; Keep the LanguageTool module (grammar checking) in the same
    ;; language as hunspell; its default is "en-US".
    (when (boundp 'flymake-languagetool-language)
      (setq flymake-languagetool-language (if (equal new "es") "es" "en-US")))
    (message "Spell dictionary: %s" new)))

;;; ### Leader bindings added in this file

(my-leader
 '(("l t i" . my/install-all-treesit-grammars)
   ("l t l" . my/list-treesit-grammars)
   ("l c" . my/ispell-toggle-dictionary)))

(provide 'my-editing)
;;; my-editing.el ends here