;;; keys.el -*- lexical-binding: t; -*-
;;; keys.el --- Modal editing with Meow & leader keys  -*- lexical-binding: t; -*-

;;; Code:

;;; ### use-package defaults

(setq use-package-always-ensure t
      use-package-always-update-on-changelog nil
      use-package-always-pin nil)

;;; ### Meow

(use-package meow
  :ensure t
  :config
  (setq meow-cheatsheet-layout meow-cheatsheet-layout-qwerty)

  (meow-define-keys 'motion
    '("j" . meow-next)
    '("k" . meow-prev)
    '("l" . meow-end-of-thing)
    '("h" . meow-beginning-of-thing))

  (meow-normal-define-key
   '("0" . meow-expand-0)
   '("9" . meow-expand-9)
   '("8" . meow-expand-8)
   '("7" . meow-expand-7)
   '("6" . meow-expand-6)
   '("5" . meow-expand-5)
   '("4" . meow-expand-4)
   '("3" . meow-expand-3)
   '("2" . meow-expand-2)
   '("1" . meow-expand-1)
   '("-" . negative-argument)
   '(";" . meow-reverse)
   '("," . meow-inner-of-thing)
   '("." . meow-bounds-of-thing)
   '("[" . meow-beginning-of-thing)
   '("]" . meow-end-of-thing)
   '("a" . meow-append)
   '("A" . meow-open-below)
   '("b" . meow-back-word)
   '("B" . meow-back-symbol)
   '("c" . meow-change)
   '("d" . meow-delete)
   '("D" . meow-backward-delete)
   '("e" . meow-next-word)
   '("E" . meow-next-symbol)
   '("f" . meow-find)
   '("g" . meow-cancel-selection)
   '("G" . meow-grab)
   '("h" . meow-left)
   '("H" . meow-left-expand)
   '("i" . meow-insert)
   '("I" . meow-open-above)
   '("j" . meow-next)
   '("J" . meow-next-expand)
   '("k" . meow-prev)
   '("K" . meow-prev-expand)
   '("l" . meow-right)
   '("L" . meow-right-expand)
   '("m" . meow-join)
   '("n" . meow-search)
   '("o" . meow-block)
   '("O" . meow-to-block)
   '("p" . meow-yank)
   '("q" . meow-quit)
   '("Q" . meow-goto-line)
   '("r" . meow-replace)
   '("R" . meow-swap-grab)
   '("s" . meow-kill)
   '("t" . meow-till)
   '("u" . meow-undo)
   '("U" . meow-undo-in-selection)
   '("v" . meow-visit)
   '("w" . meow-mark-word)
   '("W" . meow-mark-symbol)
   '("x" . meow-line)
   '("X" . meow-goto-line)
   '("y" . meow-save)
   '("Y" . meow-sync-grab)
   '("z" . meow-pop-selection)
   '("'" . repeat)
   '("<escape>" . ignore))

  ;; Special state per major mode: motion (read-only) or insert (terminal/edits).
  (setq meow-mode-state-list
        '((vterm-mode . insert)
          (term-mode . insert)
          (eshell-mode . insert)
          (comint-mode . insert)
          (eca-chat-mode . insert)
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
   ("o p" . project-dired)
   ("o f" . find-file)
   ("o r" . recentf-open-files)
   ("p p" . project-switch-project)
   ("p a" . project-remember-project)
   ("p l" . my/project-list)
   ("p d" . project-forget-project)
   ("p f" . project-find-file)
   ("s s" . consult-ripgrep)
   ("s l" . consult-line)
   ("s b" . consult-line)
   ("s m" . consult-mark)
   ("s r" . consult-register)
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
    "SPC l"   "languages"
    "SPC m"   "markdown"
    "SPC y"   "ai"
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
    "SPC o p" "project tree"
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
    "SPC y y" "chat"
    "SPC y A" "agent"
    "SPC y m" "menu"
    "SPC y u" "send"
    "SPC y R" "rewrite"))

(provide 'my-keys)
;;; keys.el ends here
