;;; my-keys.el -*- lexical-binding: t; -*-
;;; my-keys.el --- Modal editing with Evil & leader keys  -*- lexical-binding: t; -*-

;;; Code:

;;; ### use-package defaults

;; Under the Nix-managed daemon, deps come from the store; disable runtime
;; :ensure installs. Plain Emacs (MY_NIX_EMACS unset) keeps auto-install.
(setq use-package-always-ensure (null (getenv "MY_NIX_EMACS"))
      use-package-always-update-on-changelog nil
      use-package-always-pin nil)

;;; ### Evil

(use-package evil
  :ensure t
  :init
  (setq evil-want-integration t
        evil-want-keybinding nil
        evil-want-C-i-jump nil
        evil-undo-system 'undo-fu)
  :config
  ;; Initial state per major mode (mirrors previous Meow setup).
  (dolist (entry '((vterm-mode . insert)
                   (term-mode . insert)
                   (eshell-mode . insert)
                   (comint-mode . insert)
                   (special-mode . motion)
                   (magit-mode . motion)
                   (dired-mode . motion)
                   (wdired-mode . normal)
                   (elfeed-search-mode . motion)
                   (elfeed-show-mode . motion)
                   (pdf-view-mode . motion)
                   (nov-mode . motion)
                   (org-agenda-mode . motion)
                   ;; Read-only dashboard: motion keeps local keys.
                   (dashboard-mode . motion)
                   (my/projects-mode . motion)))
    (evil-set-initial-state (car entry) (cdr entry)))

  (defvar my/doom-g-map (make-sparse-keymap)
    "Keymap for the Doom-style g prefix.")
  (define-key my/doom-g-map "g" #'beginning-of-buffer)
  (define-key my/doom-g-map "J" #'my/doom-join-line-no-space)
  (define-key my/doom-g-map "f" #'find-file-at-point)
  (define-key my/doom-g-map "d" #'xref-find-definitions)
  (define-key my/doom-g-map "u" #'my/doom-operator-downcase)
  (define-key my/doom-g-map "U" #'my/doom-operator-upcase)
  (define-key my/doom-g-map "~" #'my/doom-operator-toggle-case)
  (define-key my/doom-g-map "?" #'apropos-command)
  (define-key my/doom-g-map "t" #'centaur-tabs-forward-tab)
  (define-key my/doom-g-map "T" #'centaur-tabs-backward-tab)

  (defvar my/doom-z-map (make-sparse-keymap)
    "Keymap for the Doom-style z prefix.")
  (define-key my/doom-z-map "z" #'my/doom-centered-middle)
  (define-key my/doom-z-map "t" #'my/doom-set-window-top)
  (define-key my/doom-z-map "b" #'my/doom-set-window-bottom)
  ;; Folding (treesit-fold).
  (define-key my/doom-z-map "a" #'treesit-fold-toggle)
  (define-key my/doom-z-map "c" #'treesit-fold-close)
  (define-key my/doom-z-map "o" #'treesit-fold-open)
  (define-key my/doom-z-map "O" #'treesit-fold-open-recursively)
  (define-key my/doom-z-map "m" #'treesit-fold-close-all)
  (define-key my/doom-z-map "r" #'treesit-fold-open-all)

  (defvar my/doom-m-map (make-sparse-keymap)
    "Keymap for named marks.")
  (dotimes (i 26)
    (define-key my/doom-m-map
                (char-to-string (+ 97 i))
                `(lambda ()
                   (interactive)
                   (point-to-register ,(+ 97 i))))
    (define-key my/doom-m-map
                (char-to-string (+ 65 i))
                `(lambda ()
                   (interactive)
                   (point-to-register ,(+ 65 i)))))

  ;; Motion state bindings.
  (evil-define-key 'motion 'global
    (kbd "j") #'evil-next-line
    (kbd "k") #'evil-previous-line
    (kbd "l") #'evil-forward-char
    (kbd "h") #'evil-backward-char
    (kbd "w") #'my/doom-forward-word
    (kbd "e") #'forward-word
    (kbd "b") #'my/doom-backward-word
    (kbd "W") #'my/doom-forward-WORD
    (kbd "E") #'my/doom-forward-WORD-end
    (kbd "B") #'my/doom-backward-WORD
    (kbd "0") #'move-beginning-of-line
    (kbd "^") #'my/doom-first-nonblank
    (kbd "$") #'move-end-of-line
    (kbd "g") my/doom-g-map
    (kbd "G") #'end-of-buffer
    (kbd "{") #'backward-paragraph
    (kbd "}") #'forward-paragraph
    (kbd "[") #'beginning-of-defun
    (kbd "]") #'end-of-defun
    (kbd "%") #'my/doom-match-paren
    (kbd "/") #'isearch-forward
    (kbd "*") #'my/doom-search-symbol-forward
    (kbd "#") #'my/doom-search-symbol-backward
    (kbd "C-v") #'rectangle-mark-mode)

  ;; Normal state bindings (custom Doom-style layer).
  (evil-define-key 'normal 'global
    (kbd "h") #'evil-backward-char
    (kbd "j") #'evil-next-line
    (kbd "k") #'evil-previous-line
    (kbd "l") #'evil-forward-char

    (kbd "0") #'move-beginning-of-line
    (kbd "^") #'my/doom-first-nonblank
    (kbd "$") #'move-end-of-line
    (kbd "G") #'end-of-buffer

    (kbd "1") #'digit-argument
    (kbd "2") #'digit-argument
    (kbd "3") #'digit-argument
    (kbd "4") #'digit-argument
    (kbd "5") #'digit-argument
    (kbd "6") #'digit-argument
    (kbd "7") #'digit-argument
    (kbd "8") #'digit-argument
    (kbd "9") #'digit-argument
    (kbd "-") #'negative-argument

    (kbd "a") #'evil-append
    (kbd "A") #'my/doom-append-line
    (kbd "b") #'my/doom-backward-word
    (kbd "B") #'my/doom-backward-WORD
    (kbd "c") #'my/doom-operator-change
    (kbd "d") #'my/doom-operator-delete
    (kbd "D") #'kill-line
    (kbd "e") #'forward-word
    (kbd "E") #'my/doom-forward-WORD-end
    (kbd "f") #'my/doom-find-forward
    (kbd "F") #'my/doom-find-backward
    (kbd "i") #'evil-insert
    (kbd "I") #'my/doom-insert-line
    (kbd "J") #'join-line
    (kbd "K") #'help-at-point
    (kbd "n") #'isearch-repeat-forward
    (kbd "N") #'isearch-repeat-backward
    (kbd "o") #'my/doom-open-below
    (kbd "O") #'my/doom-open-above
    (kbd "p") #'my/doom-paste-after
    (kbd "P") #'evil-paste-before
    (kbd "q") #'kmacro-start-macro-or-insert-counter
    (kbd "@") #'kmacro-end-or-call-macro
    (kbd "r") #'my/doom-replace-char
    (kbd "R") #'overwrite-mode
    (kbd "s") #'my/doom-substitute
    (kbd "t") #'my/doom-till-forward
    (kbd "T") #'my/doom-till-backward
    (kbd ";") #'my/doom-repeat-find
    (kbd ",") #'my/doom-repeat-find-reverse
    (kbd ".") #'repeat

    (kbd "u") #'undo-fu-only-undo
    (kbd "C-r") #'undo-fu-only-redo
    (kbd "v") #'evil-visual-char
    (kbd "V") #'evil-visual-line
    (kbd "C-v") #'rectangle-mark-mode
    (kbd "w") #'my/doom-forward-word
    (kbd "W") #'my/doom-forward-WORD
    (kbd "x") #'delete-char
    (kbd "X") #'delete-backward-char
    (kbd "y") #'my/doom-operator-copy
    (kbd "Y") #'my/doom-yank-to-eol
    (kbd "[") #'beginning-of-defun
    (kbd "]") #'end-of-defun
    (kbd "{") #'backward-paragraph
    (kbd "}") #'forward-paragraph
    (kbd "%") #'my/doom-match-paren
    (kbd "*") #'my/doom-search-symbol-forward
    (kbd "#") #'my/doom-search-symbol-backward
    (kbd "'") #'my/doom-jump-mark
    (kbd "`") #'my/doom-jump-mark
    (kbd "g") my/doom-g-map
    (kbd "z") my/doom-z-map
    (kbd "m") my/doom-m-map)

  (evil-mode 1)

  (global-set-key (kbd "C-=") #'text-scale-increase)
  (global-set-key (kbd "C--") #'text-scale-decrease))

;;; ### Leader (SPC)

;; SPC opens `my-leader-map' in Evil normal/motion states.
(with-eval-after-load 'evil
  (evil-define-key '(normal motion visual) 'global
    (kbd "SPC") my-leader-map)
  ;; Doom's workspace keys.
  (evil-define-key 'normal 'global
    (kbd "C-t") #'new
    (kbd "C-S-t") #'display))

;; Winner: window layout undo/redo (SPC w u / SPC w U).
(winner-mode 1)

;; Magit dispatch (the C-c C-g alias from the dotfiles).
(global-set-key (kbd "C-c C-g") #'magit-dispatch)

;; Project commands (dotfiles core/buffers.el).
(global-set-key (kbd "C-c p p") #'project-switch-project)
(global-set-key (kbd "C-c p k") #'project-forget-project)
(global-set-key (kbd "C-c p d") #'project-current)
(global-set-key (kbd "C-c p a") #'project-remember-project)
(global-set-key (kbd "C-c p l") #'my/project-list)

;;; ### Leader bindings

(my-leader
 '(("SPC" . consult-buffer)
   ("o -" . dired-jump)
   ("o f" . find-file)
   ("o r" . recentf-open-files)
   ("p p" . project-switch-project)
   ("p a" . project-remember-project)
   ("p c" . project-compile)
   ("p r" . project-recompile)
   ("p t" . project-test)
   ("p !" . project-shell-command)
   ("p l" . my/project-list)
   ("p d" . project-forget-project)
   ("p f" . project-find-file)
   ("s s" . consult-ripgrep)
   ("s l" . consult-line)
   ("s b" . consult-line)
   ("s m" . consult-mark)
   ("s r" . consult-register)
   ("s d" . consult-flymake)
   ("j j" . avy-goto-char-timer)
   ("j l" . avy-goto-line)
   ("j w" . avy-goto-word-1)
   ("g g" . magit-status)
   ("g d" . magit-dispatch)
   ("f f" . find-file)
   ("f r" . recentf-open-files)
   ("b b" . consult-buffer)
   ("b k" . kill-this-buffer)
   ("b K" . (lambda () (interactive)
              (mapc #'kill-buffer
                    (delq (current-buffer) (buffer-list)))))
   ("b l" . ibuffer)
   ("b n" . next-buffer)
   ("b p" . previous-buffer)
   ("w h" . windmove-left)
   ("w j" . windmove-down)
   ("w k" . windmove-up)
   ("w l" . windmove-right)
   ("w s" . split-window-below)
   ("w v" . split-window-right)
   ("w d" . delete-window)
   ("w c" . delete-window)
   ("w u" . winner-undo)
   ("w U" . winner-redo)
   ("z a" . treesit-fold-toggle)
   ("z c" . treesit-fold-close)
   ("z o" . treesit-fold-open)
   ("z O" . treesit-fold-open-recursively)
   ("z m" . treesit-fold-close-all)
   ("z r" . treesit-fold-open-all)
   ("q q" . save-buffers-kill-terminal)
   ("q Q" . (lambda () (interactive) (kill-emacs)))))

;;; ### which-key

(use-package which-key
  :ensure nil
  :custom
  (which-key-idle-delay 0.2)
  (which-key-max-display-length 30)
  (which-key-setup-side-window-right)
  :config
  (which-key-mode 1)
  (which-key-add-key-based-replacements
    "SPC b"   "buffers"
    "SPC f"   "files"
    "SPC g"   "git"
    "SPC o"   "open"
    "SPC p"   "project"
    "SPC q"   "quit"
    "SPC s"   "search"
    "SPC w"   "windows"
    "SPC x"   "writing"
    "SPC y"   "ai"
    "SPC z"   "fold"
    "SPC l"   "languages"
    "SPC m"   "markdown"
    "SPC y"   "agents"
    "SPC TAB" "workspaces")
  (which-key-add-key-based-replacements
    "SPC SPC" "buffer"
    "SPC b b" "switch"
    "SPC b k" "kill"
    "SPC b n" "next"
    "SPC b p" "previous"
    "SPC b l" "list"
    "SPC f f" "open"
    "SPC f r" "recent"
    "SPC f p" "find in project"
    "SPC g g" "status"
    "SPC g d" "dispatch"
    "SPC o -" "go up"
    "SPC o f" "find-file"
    "SPC o p" "project drawer"
    "SPC o D" "file manager"
    "SPC o d" "dired here"
    "SPC o q" "quick access"
    "SPC o G" "group files"
    "SPC o e" "feeds"
    "SPC o P" "passwords"
    "SPC o r" "recent files"
    "SPC p p" "switch"
    "SPC p a" "add"
    "SPC p l" "list"
    "SPC p d" "forget"
    "SPC p f" "find in project"
    "SPC q q" "quit"
    "SPC q Q" "kill emacs"
    "SPC s s" "ripgrep"
    "SPC s l" "line"
    "SPC s b" "line, current buffer"
    "SPC s m" "mark"
    "SPC s o" "org search"
    "SPC s /" "org lines"
    "SPC s r" "register"
    "SPC w h" "left"
    "SPC w j" "down"
    "SPC w k" "up"
    "SPC w l" "right"
    "SPC w s" "split below"
    "SPC w v" "split right"
    "SPC w d" "close"
    "SPC w c" "close"
    "SPC w u" "undo layout"
    "SPC w U" "redo layout"
    "SPC o t" "terminal"
    "SPC l c" "spell dictionary"
    "SPC l r" "rename"
    "SPC l a" "code actions"
    "SPC m p" "preview"
    "SPC m v" "view"
    "SPC m e" "export"
    "SPC y t" "terminal agent"
    "SPC D"   "debug"
    "SPC D b" "breakpoint"
    "SPC D d" "start"
    "SPC D n" "next"
    "SPC D c" "continue"
    "SPC D q" "quit"))

;; Better help buffers with source, references, and examples.
(use-package helpful
  :ensure t
  :bind
  ([remap describe-function] . helpful-callable)
  ([remap describe-command]  . helpful-command)
  ([remap describe-variable] . helpful-variable)
  ([remap describe-key]      . helpful-key)
  ([remap describe-symbol]   . helpful-symbol)
  :config
  (setq helpful-max-buffers 7))

(use-package elisp-demos
  :ensure t
  :after helpful
  :config
  (advice-add 'helpful-update :after #'elisp-demos-advice-helpful-update))

(provide 'my-keys)
;;; my-keys.el ends here
