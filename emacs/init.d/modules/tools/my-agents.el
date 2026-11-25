;;; my-agents.el -*- lexical-binding: t; -*-
;;; my-agents.el --- CLI coding agents in a right side vterm

;;; Commentary:
;; Detects the agent CLIs installed in PATH and runs the chosen one in
;; its own vterm buffer, shown in a right side window.

;;; Code:

;; Picker order: most common agents first.
(defconst my/agent-clis
  '(("opencode" . "opencode")
    ("freebuff" . "freebuff")
    ("claude" . "claude")
    ("codex" . "codex")
    ("gemini" . "gemini")
    ("qwen" . "qwen")
    ("crush" . "crush")
    ("goose" . "goose")
    ("aider" . "aider")
    ("pi" . "pi")
    ("cursor-agent" . "cursor-agent"))
  "Known CLI agents as (NAME . EXECUTABLE).")

(defun my/agents-installed ()
  "Return the CLI agents available in `exec-path'."
  (seq-filter (lambda (agent) (executable-find (cdr agent))) my/agent-clis))

(defun my/agent-buffer-name (name)
  "Return the vterm buffer name for agent NAME."
  (format "*agent:%s*" name))

(defun my/agent-start (name)
  "Start CLI agent NAME in a right side window at the project root."
  (interactive
   (let ((agents (my/agents-installed)))
     (unless agents (user-error "No CLI agent found in PATH"))
     (list (completing-read "Agent: " agents nil t))))
  (require 'vterm)
  (let* ((exe (or (cdr (assoc name (my/agents-installed))) name))
         (buf-name (my/agent-buffer-name name))
         (buffer (get-buffer buf-name))
         (action '((display-buffer-in-side-window)
                   (side . right) (slot . 0) (window-width . 0.45))))
    ;; Drop a buffer whose process already exited.
    (when (and buffer
               (let ((proc (get-buffer-process buffer)))
                 (or (null proc) (not (process-live-p proc)))))
      (kill-buffer buffer)
      (setq buffer nil))
    (setq buffer (get-buffer-create buf-name))
    (with-current-buffer buffer
      (unless (derived-mode-p 'vterm-mode)
        ;; vterm-mode starts the agent as its shell in the project root.
        (let ((default-directory (my/vterm--directory))
              (vterm-shell exe))
          (vterm-mode))))
    (select-window (display-buffer buffer action))))

(my-leader '(("y t" . my/agent-start)))

(provide 'my-agents)
;;; my-agents.el ends here
