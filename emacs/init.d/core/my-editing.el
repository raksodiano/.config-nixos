;;; my-editing.el -*- lexical-binding: t; -*-
;;; my-editing.el --- Editing: treesit, writing, diff, highlights  -*- lexical-binding: t; -*-

;;; Code:

;;; ### Snippets

(use-package yasnippet
  :ensure t
  :defer t
  :hook ((prog-mode . yas-minor-mode)
         (org-mode . yas-minor-mode)
         (markdown-mode . yas-minor-mode)
         (text-mode . yas-minor-mode))
  :config
  (setq yas-snippet-dirs (list (expand-file-name "snippets" my/config-directory)
                               (expand-file-name "snippets" my/emacs-data))))

(use-package yasnippet-snippets
  :ensure t
  :defer t
  :after yasnippet
  :config
  (yasnippet-snippets-initialize))

;;; ### Multiple cursors

(use-package multiple-cursors
  :ensure t
  :bind-keymap (("C-c m" . multiple-cursors-map)))

(use-package expand-region
  :ensure t
  :bind (("C-c =" . er/expand-region)))

(use-package iedit
  :ensure t
  :bind (("C-;" . iedit-mode)))

(use-package avy
  :ensure t
  :commands (avy-goto-char-timer avy-goto-line avy-goto-word-1))

;;; ### Electric pairs and indentation

(use-package smartparens
  :ensure t
  :custom
  (smartparens-enabled-hook nil)
  (smartparens-disabled-hook nil)
  :config
  (smartparens-mode 1))

;; Lisp editing: smartparens covers it; paredit kept out intentionally.
(electric-indent-mode 1)

;;; ### Format on save

;;; ### Undo

(use-package undo-fu
  :ensure t
  :custom
  (undo-limit (* 64 1024 1024))
  (undo-strong-limit (* 128 1024 1024)))

(with-eval-after-load 'meow
  ;; `meow-undo' runs `meow--kbd-undo'; point it at undo-fu.
  (setq meow--kbd-undo "C-/")
  (define-key meow-normal-state-keymap (kbd "C-/") #'undo-fu-only-undo))

(use-package undo-fu-session
  :ensure t
  :after undo-fu
  :custom
  (undo-fu-session-directory (expand-file-name "undo-fu-session" my/emacs-cache))
  (undo-fu-session-compression 'gzip)
  :config
  (undo-fu-session-global-mode +1))

;; Visual undo tree for undo-fu.
(use-package vundo
  :ensure t
  :commands (vundo)
  :custom
  (vundo-glyph-alist vundo-unicode-symbols)
  :init
  (my-leader '(("u v" . vundo))))

(defcustom my/black-args '("-q")
  "Args passed to black."
  :type '(repeat string))

(defun my-buffer-formatter ()
  "Return (CMD . ARGS) for the current buffer, or nil.
ARGS should format the file in place when FILE is appended."
  (cond
   ((derived-mode-p 'python-mode)
    (when (executable-find "black") (cons "black" my/black-args)))
   ((derived-mode-p '(js-mode typescript-mode))
    (when (executable-find "prettier") (list "prettier" "--write")))
   ((derived-mode-p 'sh-mode)
    (when (executable-find "shfmt") (list "shfmt" "-w")))
   (t nil)))

(defvar-local my--format-on-save-running nil
  "Non-nil while `my/format-on-save' is formatting the current buffer.")

(defun my/format-on-save ()
  "Run the buffer formatter after save, then reload the formatted file."
  (let ((command (my-buffer-formatter))
        (file (buffer-file-name)))
    (when (and my/format-on-save-mode
               command file
               (not my--format-on-save-running)
               (not buffer-read-only))
      (let ((my--format-on-save-running t))
        (apply #'call-process (car command) nil nil nil
               (append (cdr command) (list file)))
        (revert-buffer t t t)))))

;; Opt-in per buffer: `M-x my/format-on-save-mode'.
(define-minor-mode my/format-on-save-mode
  "Format the current buffer with its external formatter after saving."
  :lighter " Fmt"
  (if my/format-on-save-mode
      (add-hook 'after-save-hook #'my/format-on-save nil t)
    (remove-hook 'after-save-hook #'my/format-on-save t)))

;;; ### Tree-sitter

;; Grammars come from Nix (emacsWithPackages): never clone or build them here.
(use-package treesit-auto
  :ensure t
  :config
  (setq treesit-auto-install nil
        treesit-font-lock-level 4)
  (treesit-auto-add-to-auto-mode-alist))

;; Keep in sync with the `grammars' list in nixos/features/emacs.nix.
(defconst my/treesit-grammars
  '(bash c cpp css dockerfile go html javascript json kdl markdown
    markdown-inline nix python rust toml tsx typescript vue yaml)
  "Tree-sitter grammars shipped by Nix.")

(defun my/treesit-doctor ()
  "Report which Nix grammars are loadable."
  (interactive)
  (let ((buffer (get-buffer-create "*Tree-sitter Doctor*")))
    (with-current-buffer buffer
      (erase-buffer)
      (insert "Tree-sitter Doctor\n"
              (format "extra-load-path: %S\n\n" treesit-extra-load-path))
      (dolist (lang my/treesit-grammars)
        (insert (format "  [%s] %s\n"
                        (if (treesit-language-available-p lang) "x" "-")
                        lang)))
      (let ((missing (seq-remove #'treesit-language-available-p
                                 my/treesit-grammars)))
        (insert (format "\nMissing: %s\n"
                        (if missing (mapconcat #'symbol-name missing " ") "none")))))
    (pop-to-buffer buffer)))

(defun my/list-treesit-grammars ()
  "List the Nix grammars and their availability."
  (interactive)
  (let ((buffer (get-buffer-create "*Tree-sitter Grammars*")))
    (with-current-buffer buffer
      (erase-buffer)
      (insert "Nix tree-sitter grammars:\n\n")
      (dolist (lang my/treesit-grammars)
        (insert (format "  [%s] %s\n"
                        (if (treesit-language-available-p lang) "x" "-")
                        lang))))
    (pop-to-buffer buffer)))

(defun my/treesit-grammar-hint (&optional grammar)
  "Tell how to add GRAMMAR: it is owned by Nix, not by Emacs."
  (interactive
   (list (intern (completing-read "Grammar: " (mapcar #'symbol-name my/treesit-grammars)))))
  (kill-new (format "\"%s\"" grammar))
  (message "Copied \"%s\": add it to `grammars' in nixos/features/emacs.nix, then nh os switch"
           grammar))

(defun my/treesit-ensure-current ()
  "Report whether a tree-sitter parser is running in this buffer."
  (interactive)
  (let ((parser (car (treesit-parser-list))))
    (if parser
        (message "Tree-sitter parser active: %s"
                 (treesit-parser-language parser))
      (user-error "No tree-sitter parser here (mode: %s)" major-mode))))

(my-leader
 '(("l t i" . my/treesit-grammar-hint)
   ("l t l" . my/list-treesit-grammars)
   ("l t d" . my/treesit-doctor)
   ("l t e" . my/treesit-ensure-current)))

;;; ### Language modes (as dotfiles)

(use-package dotenv-mode
  :ensure t
  :mode (("\\.env\\.?.*\\'" . dotenv-mode)))

(use-package kdl-mode
  :ensure t
  :mode ("\\.kdl\\'" . kdl-mode))

(use-package web-mode
  :ensure t
  :mode (("\\.html?\\'" . web-mode)
         ("\\.css\\'" . web-mode)
         ("\\.astro\\'" . web-mode)
         ("\\.svelte\\'" . web-mode)))

;; JS/JSX/MJS use tree-sitter (its grammar supports JSX).
(add-to-list 'auto-mode-alist '("\\.js\\'" . js-ts-mode))
(add-to-list 'auto-mode-alist '("\\.mjs\\'" . js-ts-mode))

(use-package nix-mode
  :ensure t)

;; Tree-sitter Nix mode (separate MELPA package from nix-mode).
(use-package nix-ts-mode
  :ensure t
  :mode "\\.nix\\'")

(use-package vue-mode
  :ensure t
  :mode ("\\.vue\\'" . vue-mode))

(add-to-list 'auto-mode-alist '("\\.ts\\'" . typescript-ts-mode))
(add-to-list 'auto-mode-alist '("\\.mts\\'" . typescript-ts-mode))
(add-to-list 'auto-mode-alist '("\\.cts\\'" . typescript-ts-mode))
(add-to-list 'auto-mode-alist '("\\.tsx\\'" . tsx-ts-mode))
(add-to-list 'auto-mode-alist
             '("docker-compose[.-]?\\(yml\\|yaml\\)\\'" . yaml-mode))

(use-package markdown-mode
  :ensure t
  :mode ("\\.md\\'" . markdown-mode)
  :config
  (setq markdown-command "pandoc"))

;; Table of contents for Markdown files.
(use-package markdown-toc
  :ensure t
  :after markdown-mode
  :commands (markdown-toc-generate-toc markdown-toc-refresh-toc))

;; CSV/TSV viewer and editor.
(use-package csv-mode
  :ensure t
  :mode ("\\.csv\\'" "\\.tsv\\'"))

;; Preview keys under SPC m (SPC m s stays slides).
(my-leader
 '(("m p" . markdown-live-preview-mode)
   ("m v" . markdown-view-mode)
   ("m e" . markdown-export)
   ("m t" . markdown-toc-generate-toc)))

;;; ### Spell checking

;; Set before `ispell' loads: its `defcustom' keeps this value.
(setq ispell-program-name "hunspell"
      ispell-dictionary "en_US")

;; Spell checking: jinx is the primary checker (configured in my-writing.el).

(defconst my/spell-languages '("en_US" "es_ES")
  "Spell-check languages available on this system.")

(defun my/ispell-current-dictionary ()
  "Return the dictionary in effect for this buffer."
  (or (bound-and-true-p ispell-local-dictionary)
      (and (boundp 'ispell-dictionary) ispell-dictionary)
      "en_US"))

(defun my/ispell-toggle-dictionary ()
  "Toggle spell language between en_US and es_ES for jinx or ispell."
  (interactive)
  (if (bound-and-true-p jinx-mode)
      (let ((next (if (string-match-p "es_ES" (or jinx-languages "en_US"))
                      "en_US" "es_ES")))
        (setq-local jinx-languages next)
        (message "Jinx language: %s" next))
    (require 'ispell)
    (let ((next (if (equal (my/ispell-current-dictionary) "es_ES")
                    "en_US" "es_ES")))
      (ispell-change-dictionary next)
      (message "Dictionary: %s" next))))

(my-leader '(("t d" . my/ispell-toggle-dictionary)
             ("l c" . my/ispell-toggle-dictionary)))

;;; ### Extra highlights

(use-package hl-todo
  :ensure t
  :hook (prog-mode . hl-todo-mode))

(use-package highlight-indent-guides
  :ensure t
  :init
  (when (display-graphic-p)
    (setq highlight-indent-guides-method 'character
          highlight-indent-guides-character ?\|)
    (add-hook 'prog-mode-hook #'highlight-indent-guides-mode)))

(use-package rainbow-delimiters
  :ensure t
  :hook (prog-mode . rainbow-delimiters-mode))

(defun my/diff-hl-enable-if-git ()
  "Enable `diff-hl-mode' only in Git-backed buffers."
  (when (and buffer-file-name
             (eq (vc-backend buffer-file-name) 'Git))
    (diff-hl-mode 1)))

(defun my/diff-hl-dired-enable-if-git ()
  "Enable `diff-hl-dired-mode' only in Git directories."
  (when (locate-dominating-file default-directory ".git")
    (diff-hl-dired-mode 1)))

(use-package diff-hl
  :ensure t
  :defer t
  :hook
  ((prog-mode . my/diff-hl-enable-if-git)
   (text-mode . my/diff-hl-enable-if-git)
   (dired-mode . my/diff-hl-dired-enable-if-git)
   (magit-post-refresh . diff-hl-magit-post-refresh))
  :config
  ;; In GUI (pgtk) fringes are cheaper; use margin only in terminal frames.
  (unless (display-graphic-p)
    (diff-hl-margin-mode 1))
  (dolist (face '(diff-hl-margin-insert
                  diff-hl-margin-delete
                  diff-hl-margin-change
                  diff-hl-margin-reference-insert
                  diff-hl-margin-reference-delete
                  diff-hl-margin-reference-change))
    (when (facep face)
      (set-face-attribute face nil :background (face-background 'default nil t)))))


;;; ### Code folding

(use-package treesit-fold
  :ensure t
  :hook (prog-mode . (lambda ()
                       (when (and (fboundp 'treesit-parser-list)
                                  (treesit-parser-list))
                         (treesit-fold-mode 1))))
  :config
  (global-treesit-fold-indicators-mode 1))

;;; ### Clickable URLs in code
(add-hook 'prog-mode-hook #'goto-address-prog-mode)

;;; ### vi-tilde-fringe (vim-style ~ past EOB)

(use-package vi-tilde-fringe
  :ensure t
  :config
  (global-vi-tilde-fringe-mode 1))

(provide 'my-editing)
;;; my-editing.el ends here
