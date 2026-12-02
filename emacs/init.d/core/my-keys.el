;;; my-keys.el -*- lexical-binding: t; -*-
;;; my-keys.el --- Modal editing with Meow & leader keys  -*- lexical-binding: t; -*-

;;; Code:

;;; ### use-package defaults

;; Under the Nix-managed daemon, deps come from the store; disable runtime
;; :ensure installs. Plain Emacs (MY_NIX_EMACS unset) keeps auto-install.
(setq use-package-always-ensure (null (getenv "MY_NIX_EMACS"))
      use-package-always-update-on-changelog nil
      use-package-always-pin nil)

;;; ### Meow

(use-package meow
  :ensure t
  :config
  (setq meow-cheatsheet-layout meow-cheatsheet-layout-qwerty)

  (apply #'meow-define-keys
         'motion
         '(("j" . meow-next)
    ("k" . meow-prev)
    ("l" . meow-right)
    ("h" . meow-left)
    ("w" . my/doom-forward-word)
    ("e" . forward-word)
    ("b" . my/doom-backward-word)
    ("W" . my/doom-forward-WORD)
    ("E" . my/doom-forward-WORD-end)
    ("B" . my/doom-backward-WORD)
    ("0" . move-beginning-of-line)
    ("^" . my/doom-first-nonblank)
    ("$" . move-end-of-line)
    ("gg" . beginning-of-buffer)
    ("G" . end-of-buffer)
    ("{" . backward-paragraph)
    ("}" . forward-paragraph)
    ("[" . beginning-of-defun)
    ("]" . end-of-defun)
    ("%" . my/doom-match-paren)
    ("/" . isearch-forward)
    ("*" . my/doom-search-symbol-forward)
    ("#" . my/doom-search-symbol-backward)
    ("C-v" . rectangle-mark-mode)))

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

  (apply #'meow-normal-define-key
         '(("h" . meow-left)
     ("j" . meow-next)
     ("k" . meow-prev)
     ("l" . meow-right)

     ("0" . move-beginning-of-line)
     ("^" . my/doom-first-nonblank)
     ("$" . move-end-of-line)
     ("gg" . beginning-of-buffer)
     ("G" . end-of-buffer)

     ("1" . meow-digit-argument)
     ("2" . meow-digit-argument)
     ("3" . meow-digit-argument)
     ("4" . meow-digit-argument)
     ("5" . meow-digit-argument)
     ("6" . meow-digit-argument)
     ("7" . meow-digit-argument)
     ("8" . meow-digit-argument)
     ("9" . meow-digit-argument)
     ("-" . negative-argument)

     ("a" . meow-append)
     ("A" . my/doom-append-line)
     ("c" . my/doom-operator-change)
     ("d" . my/doom-operator-delete)
     ("D" . kill-line)
     ("e" . forward-word)
     ("E" . my/doom-forward-WORD-end)
     ("f" . my/doom-find-forward)
     ("F" . my/doom-find-backward)
     ("G" . end-of-buffer)
     ("i" . meow-insert)
     ("I" . my/doom-insert-line)
     ("j" . meow-next)
     ("J" . join-line)
     ("k" . meow-prev)
     ("K" . help-at-point)
     ("l" . meow-right)
     ("n" . isearch-repeat-forward)
     ("N" . isearch-repeat-backward)
     ("o" . my/doom-open-below)
     ("O" . my/doom-open-above)
     ("p" . my/doom-paste-after)
     ("P" . meow-yank)
     ("q" . keyboard-macro-start-or-end-recording)
     ("@" . call-last-kbd-macro)
     ("r" . my/doom-replace-char)
     ("R" . overwrite-mode)
     ("s" . my/doom-substitute)
     ("t" . my/doom-till-forward)
     ("T" . my/doom-till-backward)
     (";" . my/doom-repeat-find)
     ("," . my/doom-repeat-find-reverse)
     ("." . repeat)

     ("u" . undo-fu-only-undo)
     ("U" . meow-undo-in-selection)
     ("v" . meow-right-expand)
     ("V" . meow-line-expand)
     ("C-v" . rectangle-mark-mode)
     ("w" . my/doom-forward-word)
     ("W" . my/doom-forward-WORD)
     ("x" . delete-char)
     ("X" . delete-backward-char)
     ("y" . my/doom-operator-copy)
     ("Y" . my/doom-yank-to-eol)
     ("[" . beginning-of-defun)
     ("]" . end-of-defun)
     ("{" . backward-paragraph)
     ("}" . forward-paragraph)
     ("%" . my/doom-match-paren)
     ("*" . my/doom-search-symbol-forward)
     ("#" . my/doom-search-symbol-backward)
     ("'" . my/doom-jump-mark)
     ("`" . my/doom-jump-mark)
     ("<escape>" . meow-keyboard-quit)))
  (define-key meow-normal-state-keymap (kbd "g") my/doom-g-map)
  (define-key meow-normal-state-keymap (kbd "z") my/doom-z-map)
  (define-key meow-normal-state-keymap (kbd "m") my/doom-m-map)

  ;; Special state per major mode: motion (read-only) or insert (terminal/edits).
  (setq meow-mode-state-list
        '((vterm-mode . insert)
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
          ;; Read-only buffer: motion keeps the dashboard's local keys
          ;; (insert made the whole session start in insert state).
          (dashboard-mode . motion)
          (my/projects-mode . motion)))

  (meow-global-mode 1)

  (global-set-key (kbd "C-=") #'text-scale-increase)
  (global-set-key (kbd "C--") #'text-scale-decrease))

;;; ### Leader (SPC)

;; SPC opens `my-leader-map' in Meow normal/motion states; M-SPC is the keypad.
(with-eval-after-load 'meow
  (define-key meow-normal-state-keymap (kbd "SPC") my-leader-map)
  (define-key meow-motion-state-keymap (kbd "SPC") my-leader-map)
  (define-key meow-normal-state-keymap (kbd "M-SPC") #'meow-keypad)
  (define-key meow-motion-state-keymap (kbd "M-SPC") #'meow-keypad)
  (define-key meow-normal-state-keymap (kbd "C-r") #'undo-fu-only-redo)
  ;; Doom's workspace keys.
  (define-key meow-normal-state-keymap (kbd "C-t") #'new)
  (define-key meow-normal-state-keymap (kbd "C-S-t") #'display))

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
   ("?"   . meow-cheatsheet)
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
