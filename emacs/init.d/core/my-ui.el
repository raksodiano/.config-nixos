;;; my-ui.el -*- lexical-binding: t; -*-
;;; my-ui.el --- Theme, modeline, tabs, workspaces  -*- lexical-binding: t; -*-

;;; Code:

;; gruvbox-dark-hard; the matching Gruvbox palette is already in theme.nix.
(use-package gruvbox-theme
  :ensure t
  :config
  (load-theme 'gruvbox-dark-hard t)
  (setq gruvbox-style-diagnostics 'fancy))

;; Icons via nerd-icons.
(use-package nerd-icons
  :ensure t
  :custom
  (nerd-icons-scale-factor 0.95)
  (nerd-icons-default-adjust -0.2))

;; solaire-mode: needs a theme that provides solaire faces; installed not enabled.
(use-package solaire-mode
  :ensure t
  :commands solaire-global-mode)

;; Pick an installed Nerd Font for monospace; apply on every graphical frame.
;; In daemon mode `display-graphic-p' is nil during startup, so defer to frames.
(defun my/ui-apply-font (&optional frame)
  "Apply UI fonts on graphical FRAME (or selected frame)."
  (with-selected-frame (or frame (selected-frame))
    (when (display-graphic-p)
      (let ((font (cond
                   ((find-font (font-spec :family "CaskaydiaCove NF")) "CaskaydiaCove NF")
                   ((find-font (font-spec :family "JetBrainsMono Nerd Font")) "JetBrainsMono Nerd Font")
                   (t "Monospace"))))
        (set-face-attribute 'default nil :family font :inherit nil)
        (set-face-attribute 'fixed-pitch nil :family font :inherit nil)
        (set-face-attribute 'mode-line nil :height 130 :inherit 'variable-pitch)
        (set-face-attribute 'mode-line-inactive nil :height 120 :inherit 'variable-pitch)))))

(add-hook 'after-make-frame-functions #'my/ui-apply-font)
(when (display-graphic-p)
  (my/ui-apply-font))

(use-package doom-modeline
  :ensure t
  :custom
  (doom-modeline-major-mode-icon t)
  (doom-modeline-major-mode-color-icon t)
  (doom-modeline-icon t)
  (doom-modeline-buffer-file-name-style 'truncate-with-project)
  (doom-modeline-percent-position t)
  (doom-modeline-project-detection-heuristics 'force)
  (doom-modeline-enable-word-count nil)
  :config
  (doom-modeline-mode +1))

(use-package nyan-mode
  :ensure t
  :custom
  (nyan-animate-nyancat t)
  (nyan-wavy-trail t)
  :config
  (nyan-mode 1))

;; Dancing parrot on save.
(use-package parrot
  :ensure t
  :hook (after-save . parrot-start-animation)
  :custom
  (parrot-type 'emacs)
  :config
  (parrot-mode 1))

;; Brief pulse after jumps and edits.
(use-package pulsar
  :ensure t
  :custom
  (pulsar-pulse t)
  (pulsar-delay 0.05)
  (pulsar-iterations 10)
  :config
  (pulsar-global-mode 1))

;; Pac-Man game in Emacs.
(use-package pacmacs
  :ensure t
  :commands (pacmacs-start))

;;; ### Tabs

(use-package centaur-tabs
  :ensure t
  :custom
  (centaur-tabs-style "alternate")
  (centaur-tabs-height 28)
  (centaur-tabs-set-bar 'under)
  (centaur-tabs-set-icons t)
  :config
  (defun my/centaur-tabs-maybe-enable ()
    "Show tabs only after a file is opened."
    (unless centaur-tabs-mode
      (when (cl-some #'buffer-file-name (buffer-list))
        (centaur-tabs-mode +1))))
  (add-hook 'find-file-hook #'my/centaur-tabs-maybe-enable)
  (add-hook 'after-save-hook #'my/centaur-tabs-maybe-enable)
  ;; Jabber chats get no tab bar at all.
  (defun my/chat-disable-tabs ()
    "Hide the tab bar in Jabber chat buffers."
    (when (derived-mode-p 'jabber-chat-mode)
      (setq-local centaur-tabs-display-line-format nil)))
  (add-hook 'jabber-chat-mode-hook #'my/chat-disable-tabs)
  (setq centaur-tabs-hide-predicate
        (lambda ()
          (let ((name (buffer-name)))
            (or (string-match-p "\\*dashboard\\*" name)
                (derived-mode-p 'jabber-chat-mode)
                ;; Hide special buffers.
                (string-match-p "^\\*.*\\*$" name)))))
  ;; Match the empty area of the tab bar to the theme background so it
  ;; does not show up as a white/grey strip where there are no tabs.
  ;; (Use the gruvbox-dark-hard background explicitly: face-background is
  ;;  unreliable in daemon/terminal frames and can resolve to unspecified.)
  (setq centaur-tabs-background-color "#1d2021")
  (set-face-attribute 'centaur-tabs-default nil :background "#1d2021")
  (set-face-attribute 'tab-line nil :background "#1d2021")
  (set-face-attribute 'header-line nil :background "#1d2021")
  (define-key global-map (kbd "C-c t") #'centaur-tabs-forward-tab)
  (define-key global-map (kbd "C-c T") #'centaur-tabs-backward-tab))

;; Smooth pixel scrolling in graphical frames (Emacs 29+ / pgtk).
(when (fboundp 'pixel-scroll-precision-mode)
  (pixel-scroll-precision-mode 1))

(provide 'my-ui)
;;; my-ui.el ends here
