;;; my-completion.el -*- lexical-binding: t; -*-
;;; my-completion.el --- Completion: Vertico, Orderless, Consult, Corfu, Embark

;;; Code:

(use-package nerd-icons
  :ensure t)

(use-package corfu
  :ensure t
  :init
  (global-corfu-mode 1)
  :custom
  (corfu-preview-current 'insert)
  (corfu-quit-no-match nil)
  (corfu-max-width 120))

(use-package cape
  :ensure t
  :config
  (add-hook 'completion-at-point-functions
            (cape-capf-super #'cape-abbrev #'cape-dabbrev
                             #'cape-history #'cape-file #'cape-line)
            nil t))

(require 'subr-x)

(defun my/embark-preview ()
  "Preview candidate unless it's a consult command."
  (interactive)
  (unless (bound-and-true-p consult--preview-function)
    (unless (require 'embark nil t)
      (user-error "Embark not installed, aborting..."))
    (save-selected-window
      (let (embark-quit-after-action)
        (embark-dwim)))))

(defun my/enter-or-preview ()
  "Enter directory or embark preview on current candidate."
  (interactive)
  (when (> 0 vertico--index)
    (user-error "No vertico session is currently active"))
  (if (and (let ((cand (vertico--candidate)))
             (or (string-suffix-p "/" cand)
                 (and (vertico--remote-p cand)
                      (string-suffix-p ":" cand))))
           (not (equal vertico--base ""))
           (eq 'file (vertico--metadata-get 'category)))
      (vertico-insert)
    (condition-case _
        (my/embark-preview)
      (user-error (vertico-directory-enter)))))

(defun my/embark-export-write ()
  "Export current vertico candidates to a writable buffer."
  (interactive)
  (require 'embark)
  (require 'wgrep)
  (let ((embark-after-export-hook
         `(,@embark-after-export-hook
           ,(pcase-let ((`(,type . _)
                         (run-hook-with-args-until-success 'embark-candidate-collectors)))
              (pcase type
                ('consult-grep #'wgrep-change-to-wgrep-mode)
                ('file #'wdired-change-to-wdired-mode)
                ('consult-location #'occur-edit-mode)
                ('consult-xref (if (fboundp 'xref-change-to-xref-edit-mode)
                                   #'xref-change-to-xref-edit-mode
                                 (user-error "Writable xref export requires Emacs 31")))
                (_ (user-error "Embark category %S doesn't support writable export" type)))))))
    (embark-export)))

(defun my/embark-magit-status (file)
  "Run `magit-status' on repo containing FILE."
  (interactive "GFile: ")
  (magit-status (locate-dominating-file file ".git")))

(defun my/vertico-basic-remote-try-completion (string table pred point)
  (and (vertico--remote-p string)
       (completion-basic-try-completion string table pred point)))

(defun my/vertico-basic-remote-all-completions (string table pred point)
  (and (vertico--remote-p string)
       (completion-basic-all-completions string table pred point)))

(defun my/vertico-orderless-dispatch (pattern _index _total)
  "Like `orderless-affix-dispatch', but allows affixes to be escaped."
  (let ((len (length pattern))
        (alist orderless-affix-dispatch-alist))
    (when (> len 0)
      (cond
       ((and (= len 1) (alist-get (aref pattern 0) alist)) #'ignore)
       ((when-let* ((style (alist-get (aref pattern 0) alist))
                    ((not (char-equal (aref pattern (max (1- len) 1)) ?\\))))
          (cons style (substring pattern 1))))
       ((when-let* ((style (alist-get (aref pattern (1- len)) alist))
                    ((not (char-equal (aref pattern (max 0 (- len 2))) ?\\))))
          (cons style (substring pattern 0 -1))))))))

(defun my/vertico-orderless-disambiguation-dispatch (word _index _total)
  "File extension and trailing-$ dispatch."
  (let ((tofu-re
         (if (boundp 'consult--tofu-regexp)
             (concat consult--tofu-regexp "*\\\\'")
           "\\\\'")))
    (cond
     ((string-suffix-p "$" word)
      `(orderless-regexp . ,(concat (substring word 0 -1) tofu-re)))
     ((and (or minibuffer-completing-file-name
               (derived-mode-p 'eshell-mode))
           (string-match-p "\\`\\.." word))
      `(orderless-regexp . ,(concat "\\." (substring word 1) tofu-re))))))

(use-package vertico
  :ensure t
  :init
  (vertico-mode 1)
  :custom
  (vertico-cycle t)
  (vertico-count 17)
  (vertico-resize nil)
  :config
  (defun my/vertico-crm-indicator-a (args)
    (cons (format "[CRM%s] %s"
                  (replace-regexp-in-string
                   "\\`\\[.*?]\\*\\|\\[.*?]\\*\\'" ""
                   crm-separator)
                  (car args))
          (cdr args)))
  (advice-add #'completing-read-multiple :filter-args #'my/vertico-crm-indicator-a)

  (setq-default completion-in-region-function
                (lambda (&rest args)
                  (apply (if vertico-mode
                             #'consult-completion-in-region
                           #'completion--in-region)
                         args)))

  (define-key vertico-map (kbd "M-RET") #'vertico-exit-input)
  (define-key vertico-map (kbd "C-SPC") #'my/embark-preview)
  (define-key vertico-map (kbd "C-j") #'vertico-next)
  (define-key vertico-map (kbd "C-M-j") #'vertico-next-group)
  (define-key vertico-map (kbd "C-k") #'vertico-previous)
  (define-key vertico-map (kbd "C-M-k") #'vertico-previous-group)
  (define-key vertico-map (kbd "C-h")
    (lambda () (interactive)
      (when (eq 'file (vertico--metadata-get 'category))
        (call-interactively #'vertico-directory-up))))
  (define-key vertico-map (kbd "C-l")
    (lambda () (interactive)
      (when (eq 'file (vertico--metadata-get 'category))
        (call-interactively #'my/enter-or-preview))))
  (define-key vertico-map (kbd "DEL") #'vertico-directory-delete-char)

  (add-hook 'rfn-eshadow-update-overlay-hook #'vertico-directory-tidy)
  (add-hook 'minibuffer-setup-hook #'vertico-repeat-save)

  (require 'tmm)
  (advice-add #'tmm-add-prompt :after #'minibuffer-hide-completions)
  (defun my/vertico--suppress-completion-help-a (fn &rest args)
    (cl-letf (((symbol-function #'minibuffer-completion-help) #'ignore))
      (apply fn args)))
  (advice-add #'ffap-menu-ask :around #'my/vertico--suppress-completion-help-a))

(use-package orderless
  :ensure t
  :config
  (setq orderless-affix-dispatch-alist
        '((?! . orderless-without-literal)
          (?& . orderless-annotation)
          (?% . char-fold-to-regexp)
          (?` . orderless-initialism)
          (?= . orderless-literal)
          (?^ . orderless-literal-prefix)
          (?~ . orderless-flex))
        orderless-style-dispatchers
        '(my/vertico-orderless-dispatch
          my/vertico-orderless-disambiguation-dispatch))

  (add-to-list
   'completion-styles-alist
   '(my/vertico-basic-remote-try-completion
     my/vertico-basic-remote-all-completions
     "Use basic completion on remote files only"))
  (setq completion-styles '(orderless basic)
        completion-category-defaults nil
        completion-category-overrides '((file (styles orderless partial-completion)))
        orderless-component-separator #'orderless-escapable-split)
  (set-face-attribute 'completions-first-difference nil :inherit nil))

(use-package consult
  :ensure t
  :init
  (define-key global-map [remap bookmark-jump] #'consult-bookmark)
  (define-key global-map [remap goto-line] #'consult-goto-line)
  (define-key global-map [remap imenu] #'consult-imenu)
  (define-key global-map [remap Info-search] #'consult-info)
  (define-key global-map [remap locate] #'consult-locate)
  (define-key global-map [remap load-theme] #'consult-theme)
  (define-key global-map [remap recentf-open-files] #'consult-recent-file)
  (define-key global-map [remap switch-to-buffer] #'consult-buffer)
  (define-key global-map [remap switch-to-buffer-other-window] #'consult-buffer-other-window)
  (define-key global-map [remap switch-to-buffer-other-frame] #'consult-buffer-other-frame)
  (define-key global-map [remap yank-pop] #'consult-yank-pop)
  :config
  (setq consult-project-function
        (lambda (&optional _)
          (let ((proj (project-current nil)))
            (when proj (project-root proj))))
        consult-narrow-key "<"
        consult-line-numbers-widen t
        consult-async-min-input 2
        consult-async-refresh-delay 0.15
        consult-async-input-throttle 0.2
        consult-async-input-debounce 0.1)

  (consult-customize
   consult-ripgrep consult-git-grep consult-grep
   consult-bookmark consult-recent-file
   consult-source-recent-file consult-source-project-recent-file consult-source-bookmark
   :preview-key "C-SPC")
  (consult-customize
   consult-theme
   :preview-key '("C-SPC" :debounce 0.5 any))

  (defun my/vertico--consult-recentf-a (&rest _args)
    (recentf-mode +1))
  (advice-add #'consult-recent-file :before #'my/vertico--consult-recentf-a)
  (advice-add #'consult-buffer :before #'my/vertico--consult-recentf-a))

(use-package consult-dir
  :ensure t
  :init
  (define-key global-map [remap list-directory] #'consult-dir)
  (with-eval-after-load 'vertico
    (define-key vertico-map (kbd "C-x C-d") #'consult-dir)
    (define-key vertico-map (kbd "C-x C-j") #'consult-dir-jump-file))
  :config
  (setq consult-dir-project-list-function #'project-list)
  (add-to-list 'consult-dir-sources 'consult-dir--source-tramp-ssh t)
  (add-to-list 'consult-dir-sources 'consult-dir--source-tramp-local t)
  (my-leader
   '(("d h" . consult-dir))))

(use-package consult-yasnippet
  :ensure t
  :defer t
  :commands consult-yasnippet
  :init
  (define-key global-map [remap yas-insert-snippet] #'consult-yasnippet))

(use-package embark
  :ensure t
  :init
  (define-key global-map [remap describe-bindings] #'embark-bindings)
  (define-key global-map (kbd "C-;") #'embark-act)
  (define-key minibuffer-local-map (kbd "C-;") #'embark-act)
  (define-key minibuffer-local-map (kbd "C-c C-;") #'embark-export)
  (define-key minibuffer-local-map (kbd "C-c C-l") #'embark-collect)
  (define-key minibuffer-local-map (kbd "C-c C-e") #'my/embark-export-write)
  :config
  (require 'consult)
  (add-to-list 'display-buffer-alist
               '("\\*Embark Export:"
                 (display-buffer-below-selected)
                 (window-height . 0.35)))
  (define-key embark-file-map (kbd "g") #'my/embark-magit-status))

(use-package embark-consult
  :ensure t
  :after (embark consult)
  :hook (embark-collect-mode . consult-preview-at-point-mode))

(use-package marginalia
  :ensure t
  :init
  (marginalia-mode 1)
  (define-key minibuffer-local-map (kbd "M-A") #'marginalia-cycle))

(use-package nerd-icons-completion
  :ensure t
  :after marginalia
  :config
  (when (fboundp 'nerd-icons-completion-mode)
    (nerd-icons-completion-mode 1))
  (when (bound-and-true-p marginalia-mode)
    (nerd-icons-completion-marginalia-setup)))

(use-package wgrep
  :ensure t
  :commands wgrep-change-to-wgrep-mode
  :config
  (setq wgrep-auto-save-buffer t))

;; vertico-posframe needs `posframe' from `tumashu/posframe'.
(use-package posframe
  :ensure t)

;;; vertico-posframe adds a pop-up window for M-x on graphical displays
(use-package vertico-posframe
  :ensure nil
  :config
  (defun my/vertico-posframe-maybe-enable ()
    "Enable `vertico-posframe-mode' on graphical displays only."
    (when (display-graphic-p)
      (vertico-posframe-mode 1)))
  (add-hook 'vertico-mode-hook #'my/vertico-posframe-maybe-enable)
  (my/vertico-posframe-maybe-enable))

;; Candidate display transforms: directories highlighted
(use-package vertico-multiform
  :ensure nil
  :hook (vertico-mode . vertico-multiform-mode)
  :config
  (defvar +vertico-transform-functions nil)

  (cl-defmethod vertico--format-candidate :around
    (cand prefix suffix index start &context ((not +vertico-transform-functions) null))
    (dolist (fun (ensure-list +vertico-transform-functions))
      (setq cand (funcall fun cand)))
    (cl-call-next-method cand prefix suffix index start))

  (defun +vertico-highlight-directory-fn (file)
    "Highlight FILE as a directory when trailing slash."
    (when (string-suffix-p "/" file)
      (add-face-text-property 0 (length file) 'marginalia-file-priv-dir 'append file))
    file)

  (defun +vertico-highlight-enabled-mode-fn (cmd)
    "Highlight CMD when its mode is enabled."
    (let ((sym (intern cmd)))
      (with-current-buffer (nth 1 (buffer-list))
        (if (or (eq sym major-mode)
                (and
                 (memq sym minor-mode-list)
                 (boundp sym)
                 (symbol-value sym)))
            (add-face-text-property 0 (length cmd) 'font-lock-constant-face 'append cmd)))
      cmd))

  (add-to-list 'vertico-multiform-categories
               '(file
                 (+vertico-transform-functions . +vertico-highlight-directory-fn)))
  (add-to-list 'vertico-multiform-commands
               '(execute-extended-command
                 (+vertico-transform-functions . +vertico-highlight-enabled-mode-fn))))

(my-leader
 '(("a" . embark-act)))

;;; ### Large files

(use-package vlf
  :ensure nil
  :commands (vlf)
  :custom
  (vlf-batch-size-remote read-process-output-max)
  :config
  (require 'vlf-setup)
  (add-hook 'vlf-mode-hook #'so-long-mode))

(use-package so-long
  :ensure t
  :config
  (add-to-list 'so-long-mode-preserved-variables 'vlf-mode)
  (global-so-long-mode 1))

;;; ### Customisation and bookmarks

(setq custom-file (expand-file-name "custom.el" my/emacs-cache))
(when (file-exists-p custom-file)
  (load custom-file nil t))

;;; ### Persistent scratch

(defun my/scratch-state-file ()
  "Path where *scratch* is persisted."
  (expand-file-name "scratch-content.txt" my/emacs-data))

(defun my/save-scratch ()
  (when-let* ((buf (get-buffer "*scratch*"))
              ((> (buffer-size buf) 0)))
    (with-current-buffer buf
      (write-region (point-min) (point-max)
                    (my/scratch-state-file) nil 'silent))))

(defun my/restore-scratch ()
  (let ((file (my/scratch-state-file))
        (buf (get-buffer "*scratch*")))
    (when (and buf (file-exists-p file)
               (not (buffer-modified-p buf)))
      (with-current-buffer buf
        (goto-char (point-min))
        (insert-file-contents file)))))

(add-hook 'kill-emacs-hook #'my/save-scratch)
(add-hook 'emacs-startup-hook #'my/restore-scratch)

(provide 'my-completion)
;;; my-completion.el ends here
