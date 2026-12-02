;;; my-eca.el -*- lexical-binding: t; -*-
;;; my-eca.el --- Editor Code Assistant

;;; Commentary:
;; ECA integration for project-aware AI assistance.

;;; Code:

(defun my/eca-secret (name)
  "Read secret NAME from ~/.secrets, or nil if missing."
  (let ((path (expand-file-name name "~/.secrets")))
    (when (file-readable-p path)
      (with-temp-buffer
        (insert-file-contents path)
        (string-trim (buffer-string))))))

(defun my/eca-apply-credentials ()
  "Expose OpenCode credentials to ECA through environment variables."
  (let ((openrouter (my/eca-secret "opencode-openrouter.key"))
        (groq (my/eca-secret "opencode-groq.key"))
        (nvidia (my/eca-secret "opencode-nvidia.key"))
        (gemini (my/eca-secret "opencode-gemini.key"))
        (huggingface (my/eca-secret "opencode-huggingface.key"))
        (cohere (my/eca-secret "opencode-cohere.key"))
        (litellm-key (my/eca-secret "opencode-litellm.key"))
        (litellm-url (my/eca-secret "opencode-litellm.baseurl")))
    (when openrouter (setenv "OPENROUTER_API_KEY" openrouter))
    (when groq (setenv "GROQ_API_KEY" groq))
    (when nvidia (setenv "NVIDIA_API_KEY" nvidia))
    (when gemini
      (setenv "GEMINI_API_KEY" gemini)
      (setenv "GOOGLE_API_KEY" gemini))
    (when huggingface (setenv "HF_TOKEN" huggingface))
    (when cohere (setenv "COHERE_API_KEY" cohere))
    (when litellm-key (setenv "LITELLM_API_KEY" litellm-key))
    (when litellm-url (setenv "LITELLM_API_BASE" litellm-url))))

(use-package eca
  :ensure t
  :commands (eca eca-chat eca-restart)
  :init
  (my-leader
   '(("y e" . eca)))
  :hook (eca-before-initialize . my/eca-apply-credentials)
  :config
  (my/eca-apply-credentials)

  (defun my/eca-chat-tab-style ()
    "Match ECA tab-line faces to centaur-tabs."
    (face-remap-add-relative 'tab-line :background "#1d2021" :height 0.95)
    (face-remap-add-relative 'tab-line-tab :background "#31343E" :foreground "white" :box nil)
    (face-remap-add-relative 'tab-line-tab-inactive :background "#3D3C3D" :foreground "grey50" :box nil)
    (face-remap-add-relative 'tab-line-tab-current :background "#31343E" :foreground "white" :box nil)
    (face-remap-add-relative 'eca-tab-inactive-face :background "#3D3C3D" :foreground "grey50")
    (face-remap-add-relative 'eca-chat-tab-active-face :background "#31343E" :foreground "#fabd2f" :weight 'bold)
    (face-remap-add-relative 'eca-chat-tab-inactive-active-face :background "#3D3C3D" :foreground "#b8860b")
    (face-remap-add-relative 'eca-chat-tab-unread-face :foreground "#b8bb26" :weight 'bold))

  (with-eval-after-load 'eca-chat
    (add-hook 'eca-chat-mode-hook #'my/eca-chat-tab-style)))

(provide 'my-eca)
;;; my-eca.el ends here
