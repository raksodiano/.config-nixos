;;; my-keys.el -*- lexical-binding: t; -*-
;;; my-keys.el --- Modal editing (Meow) and key bindings

;;; Commentary:
;; Meow = selection-first modal layer (normal/motion/insert; insert in terminals).
;; `g' cancels selections, so the leader moved to SPC (keypad on M-SPC).
;; `general' dropped (upstream API gone); plain keymaps instead.

;;; Code:

;;; ### use-package defaults

;; Only straight-use-package-by-default: every use-package installs via straight,
;; except those marked :straight nil (built-ins provided by Nix).
(setq use-package-always-ensure nil
      use-package-always-update-on-changelog nil
      use-package-always-pin nil)

;;; ### Meow

;; Meow replaces Evil. It is selection-first and sits on top of vanilla
;; keymaps, so most package bindings keep working unchanged. The leader
;; and the state bindings are configured in `my/meow-setup'.
(use-package meow
  :ensure t
  :config
  (defun my/meow-setup ()
    "Doom-like QWERTY layout for Meow."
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
     '("<escape>" . ignore)))

  (my/meow-setup)

  ;; Terminals insert; read-only/special get motion so their bindings keep working.
  (dolist (entry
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
             (dashboard-mode . normal)
             (calibredb-search-mode . motion)
             (detached-list-mode . motion)
             (my/projects-mode . motion)))
    (add-to-list 'meow-mode-state-list entry))

  (meow-global-mode 1))

;; Text scale is not modal; keep the old global shortcuts.
(global-set-key (kbd "C-=") #'text-scale-increase)
(global-set-key (kbd "C--") #'text-scale-decrease)

;;; ### Leader

;; Replaces Doom's `map! :leader'.
(defvar my-leader-map (make-sparse-keymap)
  "Keymap for the leader key (SPC).")

;; SPC = leader in normal/motion only (insert/minibuffer keep inserting).
;;
;; Tab keys moved off `g t'/`g T' to `C-c t'/`C-c T' (Meow owns `g').

(defun my-leader (bindings)
  "Bind BINDINGS, a quoted alist of (KEY . COMMAND), in `my-leader-map'.

KEY is a string understood by `kbd'; spaces are key separators, so
\"o p\" binds the two-key sequence `o', `p'. The token \"SPC\" denotes
the leader key itself."
  (declare (indent defun))
  (dolist (binding bindings)
    ;; `kbd' already understands the spaces Doom uses as separators, so
    ;; "SPC ." becomes the two-key sequence <SPC> then ".".
    (define-key my-leader-map (kbd (car binding)) (cdr binding))))

;;; ### Meow bindings that need `my-leader-map'

;; Meow is on above; bind SPC to the leader, M-SPC to the keypad.
(with-eval-after-load 'meow
  (define-key meow-normal-state-keymap (kbd "SPC") my-leader-map)
  (define-key meow-motion-state-keymap (kbd "SPC") my-leader-map)
  (define-key meow-normal-state-keymap (kbd "M-SPC") #'meow-keypad)
  (define-key meow-motion-state-keymap (kbd "M-SPC") #'meow-keypad)
  (define-key meow-normal-state-keymap (kbd "C-t") #'new)
  (define-key meow-normal-state-keymap (kbd "C-S-t") #'display)
  (define-key meow-normal-state-keymap (kbd "C-r") #'undo-fu-only-redo))

;; NOTE: BINDINGS must be quoted (a raw dotted pair would eval the car as a call).
(my-leader
 '(("SPC" . consult-buffer)
   ("?"   . meow-cheatsheet)
   ("o -" . dired-jump)
   ("o p" . project-dired)
   ("o f" . find-file)
   ("o r" . recentf)
   ;; Doom keeps project switching on SPC p p; SPC o t is the terminal.
   ("p p" . project-switch-project)
   ;; Adding and listing projects: `project-remember-project' prompts for a
   ;; directory, `my/project-list' browses the remembered ones (buffers.el).
   ("p a" . project-remember-project)
   ("p l" . my/project-list)
   ("p d" . project-forget-project)
   ;; Evil exposed marks/registers through `' and `"; Meow has no
   ;; equivalent state commands, so keep consult's pickers under search.
   ("s m" . consult-mark)
   ("s r" . consult-register)))

;;; ### which-key

;; Built into Emacs 31; configured to appear as quickly as in Doom.
(use-package which-key
  :straight nil
  :custom
  (which-key-idle-delay 0)
  (which-key-max-display-length 30)
  (which-key-setup-side-window-right)
  :config
  (which-key-mode 1)
  ;; Leader prefixes; keep in sync; no leading "+".
  (which-key-add-key-based-replacements
    "SPC b"   "buffers"
    "SPC c"   "check"
    "SPC d"   "dirs"
    "SPC f"   "files"
    "SPC g"   "git"
    "SPC l"   "lsp"
    "SPC l t" "treesit"
    "SPC m"   "doc"
    "SPC n"   "notes"
    "SPC n j" "journal"
    "SPC n r" "roam"
    "SPC o"   "open"
    "SPC o W" "writer"
    "SPC p"   "project"
    "SPC q"   "quit"
    "SPC s"   "search"
    "SPC TAB" "workspace"
    "SPC t"   "tree"
    "SPC w"   "windows"
    "SPC x"   "writing"
    "SPC y"   "ai")

  ;; Leaf labels: replace what the page already says. Deferred cmds OK.
  (which-key-add-key-based-replacements
    ;; buffers
    "SPC b b" "switch in workspace"
    "SPC b B" "switch in all"
    "SPC b I" "list in workspace"
    "SPC b l" "list all"
    "SPC b k" "kill"
    "SPC b K" "kill others"
    "SPC b n" "next"
    "SPC b p" "previous"
    ;; files
    "SPC f f" "open"
    "SPC f r" "recent"
    "SPC f p" "find in project"
    ;; project
    "SPC p p" "switch"
    "SPC p a" "add"
    "SPC p l" "list"
    "SPC p d" "forget"
    ;; open
    "SPC o -" "go up"
    "SPC o e" "feeds"
    "SPC o f" "file"
    "SPC o p" "project tree"
    "SPC o r" "recent files"
    "SPC o t" "terminal"
    "SPC o P" "passwords"
    "SPC o s" "sessions"
    "SPC o S" "list sessions"
    "SPC o W f" "focus section"
    "SPC o W s" "split view"
    "SPC o W w" "toggle"
    "SPC o W q" "exit focus"
    ;; search and git
    "SPC ?"   "cheatsheet"
    "SPC s s" "ripgrep"
    "SPC s l" "line"
    "SPC s b" "line, current buffer"
    "SPC s m" "marks"
    "SPC s r" "registers"
    "SPC g g" "status"
    "SPC g d" "dispatch"
    ;; tree, check, capture, act
    "SPC t t" "toggle"
    "SPC t k" "keycast"
    "SPC c l" "correct text"
    "SPC c c" "compile"
    "SPC c C" "recompile"
    "SPC j c" "capture"
    "SPC a" "act on thing"
    "SPC SPC" "buffer"
    "SPC <" "buffer in all"
    "SPC ," "buffer in workspace"
    ;; doc
    "SPC m a" "attach"
    "SPC m i" "clock in"
    "SPC m o" "clock out"
    "SPC m c" "clock goto"
    "SPC m x" "clock cancel"
    "SPC m e" "export"
    "SPC m v" "view"
    "SPC m p" "live preview"
    "SPC m s" "slides"
    ;; notes
    "SPC n d" "search notes"
    "SPC n p" "pomodoro"
    "SPC n P" "stop pomodoro"
    "SPC n r f" "find node"
    "SPC n r i" "insert link"
    "SPC n r c" "capture"
    "SPC n r l" "backlinks"
    "SPC n j p" "today"
    "SPC n j w" "work"
    ;; lsp and treesit
    "SPC l i" "install servers"
    "SPC l l" "list servers"
    "SPC l s" "status"
    "SPC l r" "restart"
    "SPC l d" "doctor"
    "SPC l +" "install for this mode"
    "SPC l c" "dictionary"
    "SPC l t i" "install all"
    "SPC l t l" "list"
    "SPC l t d" "doctor"
    "SPC l t e" "ensure installed"
    ;; writing
    "SPC x w" "writer room"
    "SPC x o" "centered text"
    "SPC _ t" "synonyms"
    ;; ai
    "SPC y i" "install models"
    "SPC y c" "chat"
    "SPC y w" "write"
    "SPC y t" "translate"
    "SPC y s" "summarize"
    "SPC y r" "review code"
    "SPC y C" "complete code"
    "SPC y e" "edit code"
    "SPC y p" "proofread"
    "SPC y g" "fix grammar"
    "SPC y d" "define word"
    "SPC y l" "make list"
    "SPC y P" "provider"
    ;; dirs and docker
    "SPC d d" "containers"
    "SPC d h" "directory"
    ;; quit
    "SPC q q" "quit"
    "SPC q Q" "quit, no save"
    "SPC q s" "save session"
    "SPC q l" "load session"
    ;; workspaces
    "SPC TAB TAB" "list"
    "SPC TAB ." "switch to"
    "SPC TAB `" "last used"
    "SPC TAB n" "new"
    "SPC TAB N" "new named"
    "SPC TAB l" "load saved"
    "SPC TAB s" "save"
    "SPC TAB x" "clear session"
    "SPC TAB d" "delete"
    "SPC TAB D" "delete saved"
    "SPC TAB r" "rename"
    "SPC TAB R" "restore session"
    "SPC TAB ]" "right"
    "SPC TAB [" "left"
    "SPC TAB 1" "workspace 1"
    "SPC TAB 2" "workspace 2"
    "SPC TAB 3" "workspace 3"
    "SPC TAB 4" "workspace 4"
    "SPC TAB 5" "workspace 5"
    "SPC TAB 6" "workspace 6"
    "SPC TAB 7" "workspace 7"
    "SPC TAB 8" "workspace 8"
    "SPC TAB 9" "workspace 9"
    "SPC TAB 0" "last workspace")

    ;; Prefix replacements (same rule).
  (which-key-add-key-based-replacements
    "C-c p"   "project"
    "C-c p p" "switch"
    "C-c p a" "add"
    "C-c p l" "list"
    "C-c p k" "delete"
    "C-c p d" "current"
    "C-c m"   "multiple cursors"
    "C-c g"   "status"
    "C-c C-g" "dispatch"
    "C-c M-g" "file dispatch"
    "C-c C-f" "open directory"
    "C-c C-d" "directory at point"
    "C-c C-p" "project drawer"
    "C-c t"   "tab right"
    "C-c T"   "tab left"
    "C-c e"   "chat"
    "M-&"     "shell command"
    ;; `M-<digit>' = workspace switcher (see ui.el).
    "M-1" "workspace 1"
    "M-2" "workspace 2"
    "M-3" "workspace 3"
    "M-4" "workspace 4"
    "M-5" "workspace 5"
    "M-6" "workspace 6"
    "M-7" "workspace 7"
    "M-8" "workspace 8"
    "M-9" "workspace 9"
    "M-0" "last workspace"))

;;; ### Common DOOM-like bindings

;; These live here (not in a module) because every module can rely on them.
;; `SPC' and `SPC o -' are already bound above, so they are not repeated.
(my-leader
 '(("b b"  . persp-switch-to-buffer)
   ("b B"  . switch-to-buffer)
   ("b I"  . buffers)
   ("b k"  . kill-this-buffer)
   ("b K"  . (lambda () (interactive)
               (mapc #'kill-buffer (delq (current-buffer) (buffer-list)))))
   ("b l"  . ibuffer)
   ;; Workspace-aware cycling; defined in ui.el next to the workspace
   ;; library. Plain `next-buffer' is unusable here: persp-mode's frame
   ;; `buffer-predicate' caches the buffer list for two seconds and the
   ;; built-in walk stops on the first buffer the stale list allows.
   ("b n"  . my/next-buffer)
   ("b p"  . my/previous-buffer)
   ("f f"  . find-file)
   ("f r"  . recentf-open-files)
   ("f p"  . project-find-file)
   ("g g"  . magit-status)
   ("g d"  . magit-dispatch)
   ("s b"  . consult-line)
   ("s l"  . consult-line)
   ("s s"  . consult-ripgrep)
   ("t t"  . dirvish-side)
   ("w /"  . split-window-right)
   ("w -"  . split-window-below)
   ("w d"  . delete-window)
   ("w m"  . delete-other-windows)
   ("q q"  . save-buffers-kill-terminal)
   ("q Q"  . (lambda () (interactive) (kill-emacs)))))

;;; ### Window bindings

(my-leader
 '(("w h" . windmove-left)
   ("w j" . windmove-down)
   ("w k" . windmove-up)
   ("w l" . windmove-right)
   ("w s" . split-window-below)
   ("w v" . split-window-right)
   ("w c" . delete-window)
   ("w u" . winner-undo)
   ("w U" . winner-redo)))

;; The `SPC w' page already says the keys manage windows, so which-key only
;; needs the action. Without replacements it repeats the command names
;; ("windmove-left", "split-window-right", "delete-other-windows", ...),
;; which restate the page and hide what the key actually does.
(which-key-add-key-based-replacements
  "SPC w h" "left"
  "SPC w j" "down"
  "SPC w k" "up"
  "SPC w l" "right"
  "SPC w s" "split below"
  "SPC w -" "split below"
  "SPC w v" "split right"
  "SPC w /" "split right"
  "SPC w d" "close"
  "SPC w c" "close"
  "SPC w m" "close others"
  "SPC w u" "undo"
  "SPC w U" "redo")


(provide 'my-keys)
;;; my-keys.el ends here
