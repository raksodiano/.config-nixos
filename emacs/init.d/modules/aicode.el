;;; aicode.el -*- lexical-binding: t; -*-
;;; aicode.el --- AI: gptel chat/agent and ECA panel

;;; Code:

(defun my/gptel-secret (host)
  "Return the API key stored for HOST in ~/.secrets, or nil."
  (when-let* ((entry (car (auth-source-search :host host :max 1 :require '(:secret))))
              (secret (plist-get entry :secret)))
    (string-trim-right
     (if (functionp secret)
         (encode-coding-string (funcall secret) 'utf-8)
       secret)
     "[\n\r]+")))

(defun my/gptel-fetch-models (url &optional headers pred)
  "Return model IDs advertised by URL, or nil."
  (condition-case nil
      (let* ((url-request-extra-headers headers)
             (buf (url-retrieve-synchronously url t t 5)))
        (when buf
          (unwind-protect
              (with-current-buffer buf
                (goto-char (point-min))
                (re-search-forward "^[[:space:]]*$" nil t)
                (let* ((json (json-parse-string
                              (buffer-substring-no-properties (point) (point-max))
                              :object-type 'alist :array-type 'list))
                       (key (if (assq 'data json) 'data 'models))
                       (field (if (eq key 'data) 'id 'name))
                       (entries (cdr (assq key json))))
                  (delq nil
                        (mapcar (lambda (entry)
                                  (when (or (null pred) (funcall pred entry))
                                    (let ((id (cdr (assq field entry)))) id)))
                                entries))))
            (kill-buffer buf))))
    (error nil)))

(defun my/gptel-backend (name)
  "Return the registered gptel backend NAME, or nil."
  (and (boundp 'gptel--known-backends)
       (alist-get name gptel--known-backends nil nil #'equal)))

(use-package gptel
  :ensure t
  :defer t
  :custom
  (gptel-default-mode 'org-mode)
  :config
  ;; Backends: selectable in `gptel-menu' (SPC y m).
  (gptel-make-deepseek "DeepSeek" :key 'gptel-api-key :stream t)
  (gptel-make-openai "OpenRouter"
    :host "openrouter.ai"
    :endpoint "/api/v1/chat/completions"
    :key 'gptel-api-key
    :stream t
    :models '("openai/gpt-oss-120b" "google/gemini-2.5-flash"))
  ;; Default backend; model follows the backend's default when unset.
  (when-let* ((backend (or (my/gptel-backend "DeepSeek")
                           (my/gptel-backend "OpenRouter"))))
    (setq gptel-backend backend)
    (when (equal (gptel-backend-name backend) "DeepSeek")
      (setq gptel-model 'deepseek-flash)))
  (setq gptel-display-buffer-action
        '((display-buffer-in-side-window) . ((side . right) (slot . 0) (window-width . 0.4)))))
(my-leader
 '(("y y" . gptel)
   ("y A" . my/gptel-agent)
   ("y e" . eca)
   ("y E" . eca-switch-to-chat)
   ("y m" . gptel-menu)
   ("y u" . gptel-send)
   ("y R" . gptel-rewrite)
   ("y s" . gptel-send)
   ("y w" . gptel-write-file)
   ("y d" . gptel-define-word)))

;;; ### ECA (external agent server, Kilo-Code-like workflow)

(use-package eca
  :ensure t
  :defer t
  :commands (eca eca-switch-to-chat eca-switch-to-project-chat)
  :init
  ;; Chat panel on the right; file edits reviewed as smerge diffs.
  (setq eca-chat-use-side-window t
        eca-chat-window-side 'right
        eca-chat-window-width 0.42
        eca-chat-diff-tool 'smerge)
  :config
  ;; Chat buffers belong to the current workspace.
  (add-hook 'eca-chat-mode-hook
            (lambda ()
              (when (fboundp 'add-buffer-to-workspace)
                (add-buffer-to-workspace (current-buffer))))))

;; File-editing agent for SPC y A: same gptel chat, with tools.
(with-eval-after-load 'gptel
  (defun my/gptel-agent--safe-path (path)
    "Return an absolute PATH, refusing sensitive files."
    (let ((full (expand-file-name (or path "") default-directory)))
      (when (or (string-match-p "\\(^\\|/\\)\\.env\\'" (file-name-nondirectory full))
                (string-match-p "/\\.secrets\\(/\\|$\\)" full)
                (string-match-p "/secrets\\(/\\|$\\)" full))
        (error "Refusing to access sensitive path: %s" full))
      full))

  (defun my/gptel-tool-read-file (path)
    "Read and return the contents of PATH."
    (let ((full (my/gptel-agent--safe-path path)))
      (unless (file-readable-p full)
        (error "Cannot read file: %s" full))
      (with-temp-buffer
        (insert-file-contents full)
        (buffer-string))))

  (defun my/gptel-tool-write-file (path content)
    "Write CONTENT to PATH, creating parent directories."
    (let ((full (my/gptel-agent--safe-path path)))
      (make-directory (file-name-directory full) t)
      (with-temp-buffer
        (insert content)
        (write-region (point-min) (point-max) full nil 'silent))
      (format "Wrote %d bytes to %s" (length (or content "")) full)))

  (defun my/gptel-tool-edit-file (path old-string new-string)
    "Replace the first occurrence of OLD-STRING with NEW-STRING in PATH."
    (let* ((full (my/gptel-agent--safe-path path))
           (content (with-temp-buffer
                      (insert-file-contents full)
                      (buffer-string)))
           (start (string-match (regexp-quote old-string) content)))
      (unless start
        (error "Old string not found in %s" full))
      (let* ((end (+ start (length old-string)))
             (new-content (concat (substring content 0 start)
                                  new-string
                                  (substring content end))))
        (with-temp-buffer
          (insert new-content)
          (write-region (point-min) (point-max) full nil 'silent))
        (format "Replaced %d characters in %s" (length old-string) full))))

  (defun my/gptel-tool-list-files (path)
    "List non-hidden files and directories in PATH."
    (let ((full (my/gptel-agent--safe-path path)))
      (unless (file-directory-p full)
        (error "Not a directory: %s" full))
      (mapconcat #'identity
                 (cl-remove-if (lambda (name) (member name '("." "..")))
                               (directory-files full nil nil t))
                 "\n")))

  (defvar my/gptel-agent-tools
    (list
     (gptel-make-tool
      :function #'my/gptel-tool-read-file
      :name "read_file"
      :description "Read the contents of a file.  Use this before editing a file."
      :args (list '(:name "path" :type string :description "Path to the file"))
      :confirm nil)
     (gptel-make-tool
      :function #'my/gptel-tool-write-file
      :name "write_file"
      :description "Write CONTENT to PATH, creating the file if needed."
      :args (list '(:name "path" :type string :description "Path to the file")
                  '(:name "content" :type string :description "Full file contents"))
      :confirm t)
     (gptel-make-tool
      :function #'my/gptel-tool-edit-file
      :name "edit_file"
      :description "Replace the first occurrence of OLD_STRING with NEW_STRING in PATH."
      :args (list '(:name "path" :type string :description "Path to the file")
                  '(:name "old_string" :type string :description "Exact text to replace")
                  '(:name "new_string" :type string :description "Replacement text"))
      :confirm t)
     (gptel-make-tool
      :function #'my/gptel-tool-list-files
      :name "list_files"
      :description "List files and directories in PATH."
      :args (list '(:name "path" :type string :description "Directory path"))
      :confirm nil))
    "gptel tools used by the in-Emacs file-editing agent."))

(defcustom my/gptel-agent-backend-name nil
  "Preferred gptel backend for `my/gptel-agent'.
When nil, use the current gptel backend."
  :type '(choice (const :tag "Auto (current)" nil) string)
  :group 'gptel)

(defcustom my/gptel-agent-model nil
  "Model symbol for `my/gptel-agent'.
When nil, follow the selected backend."
  :type '(choice (const :tag "Auto" nil) symbol)
  :group 'gptel)

(defun my/gptel-agent--backend ()
  "Return the (BACKEND . MODEL) pair used by `my/gptel-agent'."
  (let ((backend (or (and my/gptel-agent-backend-name
                          (my/gptel-backend my/gptel-agent-backend-name))
                     gptel-backend
                     (my/gptel-backend "DeepSeek")
                     (my/gptel-backend "OpenRouter"))))
    (cons backend
          (or my/gptel-agent-model
              (if (and backend
                       (equal (gptel-backend-name backend) "DeepSeek"))
                  'deepseek-flash
                gptel-model)))))

(defun my/gptel-agent (prompt)
  "Start a gptel chat with file-editing tools for PROMPT.
Writes and edits ask for confirmation; sensitive paths are refused."
  (interactive "sAsk gptel agent: ")
  (require 'gptel)
  (let* ((target (my/gptel-agent--backend))
         (backend (car target))
         (model (cdr target))
         (buf (gptel "*gptel-agent*")))
    (with-current-buffer buf
      (setq-local gptel-backend backend)
      (setq-local gptel-model model)
      (setq-local gptel-tools my/gptel-agent-tools)
      (setq-local gptel-system-prompt
                  "You are an agent that edits files inside Emacs.  Use the provided tools to read, edit, write and list files.  Read a file before editing it, make minimal changes, and explain what you changed.")
      (setq-local gptel-confirm-tool-calls 'auto)
      (gptel-request prompt))
    (display-buffer buf gptel-display-buffer-action)))

(provide 'my-aicode)
;;; aicode.el ends here
