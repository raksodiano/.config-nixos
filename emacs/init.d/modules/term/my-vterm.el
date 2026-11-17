;;; my-vterm.el -*- lexical-binding: t; -*-
;;; my-vterm.el --- Terminal popup (Doom's SPC o t)

;;; Code:

;; vterm comes from Nix (emacsWithPackages): the native module is prebuilt.
(defvar my/vterm-buffer-name "*vterm*"
  "Buffer used by `my/vterm-toggle'.")

(defun my/vterm--directory ()
  "Directory for a new vterm: project root when inside one."
  (let ((proj (and (fboundp 'project-current) (project-current nil))))
    (if proj
        (if (fboundp 'project-root) (project-root proj) default-directory)
      default-directory)))

(use-package vterm
  :ensure nil
  :commands (vterm)
  :custom
  (vterm-shell (or (getenv "SHELL") "/bin/bash"))
  (vterm-max-scrollback 10000)
  (vterm-kill-buffer-on-exit t)
  :config
  (add-hook 'vterm-mode-hook (lambda () (display-line-numbers-mode -1)))
  ;; Meow runs the terminal in insert state; keep a literal ESC for the shell.
  (define-key vterm-mode-map (kbd "C-c C-e") #'vterm-send-escape))

(defun my/vterm-toggle ()
  "Toggle a vterm popup at the bottom, like Doom's `+vterm/toggle'.
Uses a bottom side window (25% height) in the current project root."
  (interactive)
  (require 'vterm nil t)
  (let ((buf (get-buffer my/vterm-buffer-name)))
    (if (and buf (get-buffer-window buf))
        (delete-window (get-buffer-window buf))
      (let ((default-directory (my/vterm--directory)))
        (setq buf (get-buffer-create my/vterm-buffer-name))
        (with-current-buffer buf
          (unless (eq major-mode 'vterm-mode)
            (vterm-mode)))
        (display-buffer buf '((display-buffer-in-side-window)
                              (side . bottom) (slot . 0)
                              (window-height . 0.25)))
        (select-window (get-buffer-window buf))))))

(my-leader '(("o t" . my/vterm-toggle)))

(provide 'my-vterm)
;;; my-vterm.el ends here
