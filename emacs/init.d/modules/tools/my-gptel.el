;;; my-gptel.el -*- lexical-binding: t; -*-
;;; my-gptel.el --- LLM chat and editing with gptel

;;; Commentary:
;; gptel configured with the same provider credentials used by OpenCode.

;;; Code:

(defun my/gptel-secret (name)
  "Read secret NAME from ~/.secrets, or nil if missing."
  (let ((path (expand-file-name name "~/.secrets")))
    (when (file-readable-p path)
      (with-temp-buffer
        (insert-file-contents path)
        (string-trim (buffer-string))))))

(defvar my/gptel-model-endpoints nil
  "Alist of (BACKEND-NAME . (MODELS-URL . KEY)) for dynamic model refresh.")

(defvar my/gptel--fetch-pending 0
  "Number of pending model fetches.")

(defun my/gptel--extract-model-ids (json)
  "Extract model IDs from JSON response."
  (let* ((data (or (alist-get 'data json)
                   (alist-get 'models json)))
         (ids (delq nil
                    (mapcar (lambda (m)
                              (or (alist-get 'id m)
                                  (let ((name (alist-get 'name m)))
                                    (when (stringp name)
                                      (if (string-prefix-p "models/" name)
                                          (substring name 7)
                                        name)))))
                            data))))
    (mapcar #'intern ids)))

(defun my/gptel-refresh-backend-models (backend-name models-url key &optional headers)
  "Refresh BACKEND-NAME models from MODELS-URL asynchronously."
  (when (and backend-name models-url key)
    (cl-incf my/gptel--fetch-pending)
    (when (and (= my/gptel--fetch-pending 1)
               (fboundp 'parrot-start-animation))
      (parrot-start-animation))
    (let ((buf (generate-new-buffer " *gptel-models*"))
          (args (append (list "curl" "-sS" "--max-time" "8")
                        (or headers (list "-H" (concat "Authorization: Bearer " key)))
                        (list models-url))))
      (make-process
       :name (format "gptel-models-%s" backend-name)
       :buffer buf
       :command args
       :sentinel
       (lambda (proc _event)
         (when (memq (process-status proc) '(exit signal))
           (when (zerop (process-exit-status proc))
             (with-current-buffer (process-buffer proc)
               (condition-case nil
                   (let ((ids (my/gptel--extract-model-ids
                               (json-parse-string (buffer-string) :object-type 'alist))))
                     (when ids
                       (when-let ((backend (gptel-get-backend backend-name)))
                         (setf (gptel-backend-models backend) ids)
                         (message "gptel: %s models updated (%d)" backend-name (length ids)))))
                 (error nil))))
           (when (buffer-live-p (process-buffer proc))
             (kill-buffer (process-buffer proc)))
           (setq my/gptel--fetch-pending (max 0 (1- my/gptel--fetch-pending)))
           (when (and (zerop my/gptel--fetch-pending)
                      (fboundp 'parrot-stop-animation))
             (parrot-stop-animation))))))))

(defun my/gptel-refresh-models ()
  "Refresh models for all configured backends."
  (interactive)
  (dolist (entry my/gptel-model-endpoints)
    (pcase-let ((`(,name ,url ,key . ,rest) entry))
      (my/gptel-refresh-backend-models name url key (plist-get rest :headers)))))

(use-package gptel
  :ensure t
  :commands (gptel gptel-send gptel-menu)
  :init
  (my-leader
   '(("y g" . gptel)
     ("y s" . gptel-send)
     ("y m" . gptel-menu)
     ("y r" . my/gptel-refresh-models)))
  :config
  (setq gptel-default-mode 'org-mode)

  (let ((openrouter (my/gptel-secret "opencode-openrouter.key"))
        (groq (my/gptel-secret "opencode-groq.key"))
        (nvidia (my/gptel-secret "opencode-nvidia.key"))
        (gemini (my/gptel-secret "opencode-gemini.key"))
        (huggingface (my/gptel-secret "opencode-huggingface.key"))
        (cohere (my/gptel-secret "opencode-cohere.key"))
        (litellm-key (my/gptel-secret "opencode-litellm.key"))
        (litellm-url (my/gptel-secret "opencode-litellm.baseurl")))

    (setq my/gptel-model-endpoints nil)

    (when openrouter
      (gptel-make-openai "OpenRouter"
        :host "openrouter.ai"
        :endpoint "/api/v1/chat/completions"
        :stream t
        :key openrouter
        :models '(loading-models))
      (push (list "OpenRouter" "https://openrouter.ai/api/v1/models" openrouter)
            my/gptel-model-endpoints))

    (when groq
      (gptel-make-openai "Groq"
        :host "api.groq.com"
        :endpoint "/openai/v1/chat/completions"
        :stream t
        :key groq
        :models '(loading-models))
      (push (list "Groq" "https://api.groq.com/openai/v1/models" groq)
            my/gptel-model-endpoints))

    (when nvidia
      (gptel-make-openai "NVIDIA"
        :host "integrate.api.nvidia.com"
        :endpoint "/v1/chat/completions"
        :stream t
        :key nvidia
        :models '(loading-models))
      (push (list "NVIDIA" "https://integrate.api.nvidia.com/v1/models" nvidia)
            my/gptel-model-endpoints))

    (when gemini
      (gptel-make-gemini "Gemini"
        :stream t
        :key gemini
        :models '(loading-models))
      (push (list "Gemini" "https://generativelanguage.googleapis.com/v1beta/models" gemini
                  :headers (list "-H" (concat "x-goog-api-key: " gemini)))
            my/gptel-model-endpoints))

    (when huggingface
      (gptel-make-openai "HuggingFace"
        :host "router.huggingface.co"
        :endpoint "/v1/chat/completions"
        :stream t
        :key huggingface
        :models '(loading-models))
      (push (list "HuggingFace" "https://router.huggingface.co/v1/models" huggingface)
            my/gptel-model-endpoints))

    (when cohere
      (gptel-make-openai "Cohere"
        :host "api.cohere.com"
        :endpoint "/compatibility/v1/chat/completions"
        :stream t
        :key cohere
        :models '(loading-models))
      (push (list "Cohere" "https://api.cohere.com/v1/models" cohere)
            my/gptel-model-endpoints))

    (when (and litellm-key litellm-url)
      (let* ((url (url-generic-parse-url litellm-url))
             (host (url-host url))
             (port (url-port-if-non-default url))
             (path (or (car (url-path-and-query url)) ""))
             (path (if (string-empty-p path) "/v1" path))
             (path (string-remove-suffix "/" path))
             (endpoint (if (string-suffix-p "/chat/completions" path)
                           path
                         (concat path "/chat/completions")))
             (models-endpoint (concat (string-remove-suffix "/chat/completions" endpoint) "/models"))
             (base (format "%s://%s" (or (url-type url) "https")
                           (if port (format "%s:%s" host port) host))))
        (gptel-make-openai "LiteLLM"
          :host (if port (format "%s:%s" host port) host)
          :protocol (or (url-type url) "https")
          :endpoint endpoint
          :stream t
          :key litellm-key
          :models '(loading-models))
        (push (list "LiteLLM" (concat base models-endpoint) litellm-key)
              my/gptel-model-endpoints)))

    (gptel-make-openai "llama.cpp"
      :host "127.0.0.1:8080"
      :endpoint "/v1/chat/completions"
      :stream t
      :protocol "http"
      :key "local"
      :models '(loading-models))
    (push (list "llama.cpp" "http://127.0.0.1:8080/v1/models" "local")
          my/gptel-model-endpoints)

    (my/gptel-refresh-models)

    (setq gptel-backend (or (gptel-get-backend "OpenRouter")
                            (gptel-get-backend "Groq")
                            (gptel-get-backend "Gemini")
                            gptel-backend)
          gptel-model (or (car (gptel-backend-models gptel-backend))
                          gptel-model))))

(provide 'my-gptel)
;;; my-gptel.el ends here
