;;; my-dired.el -*- lexical-binding: t; -*-
;;; my-dired.el --- Dired config + dirvish file manager/drawer

;;; Code:

;;; ### Dired

(eval-after-load 'dired
  (lambda ()
    ;; Directories first; -A keeps dotfiles sans `.'/`..'; -h human sizes.
    (setq dired-listing-switches "-Alh --group-directories-first")
    ;; Auto-refresh dired buffers when the directory changes on disk.
    (setq dired-auto-revert-buffer t)
    ;; Move deletions to trash when available.
    (setq delete-by-moving-to-trash t)
    (setq dired-create-destination-dirs 'ask
          dired-vc-rename-file t)
    (add-hook 'dired-mode-hook #'dired-hide-details-mode)
    (define-key dired-mode-map (kbd "N") #'dired-create-empty-file)
    (define-key dired-mode-map (kbd "R") #'dired-do-rename)
    (define-key dired-mode-map (kbd "C") #'dired-do-copy)
    (define-key dired-mode-map (kbd "S") #'dired-do-symlink)
    (define-key dired-mode-map (kbd "H") #'dired-do-hardlink)
    ;; `..' not listed; give "up" its own key.
    (define-key dired-mode-map (kbd "-") #'dired-up-directory)
    (define-key dired-mode-map (kbd "<backspace>") #'dired-up-directory)
    (setq dired-dwim-target #'dired-dwim-target-recent)))

;; Evil motion state overrides global motion keys in Dired.
(with-eval-after-load 'evil
  (evil-define-key 'motion dired-mode-map
    (kbd "RET") #'dired-find-file
    (kbd "<return>") #'dired-find-file
    (kbd "f") #'dired-find-file
    (kbd "^") #'dired-up-directory))

;; Dirvish manages the drawer; suppress line numbers for it too.
(defun my/dired-disable-line-numbers ()
  "Keep line numbers out of Dired and Dirvish buffers."
  (when (and (bound-and-true-p display-line-numbers-mode)
             (or (derived-mode-p 'dired-mode)
                 (derived-mode-p 'dirvish-directory-view-mode)
                 (derived-mode-p 'dirvish-misc-mode)
                 (derived-mode-p 'dirvish-special-preview-mode)))
    (display-line-numbers-mode -1)))

(add-hook 'display-line-numbers-mode-hook #'my/dired-disable-line-numbers)

(defun my/dired-ls-hidden-first (orig &rest args)
  "Run ORIG with C collation so dot entries sort before letters."
  (let ((process-environment (cons "LC_ALL=C" process-environment)))
    (apply orig args)))

(advice-add 'insert-directory :around #'my/dired-ls-hidden-first)

;;; ### Dirvish (file manager and project drawer)

(use-package dirvish
  :ensure t
  :commands (dirvish dirvish-dwim)
  :bind
  ("C-c C-f" . dirvish)
  ("C-c C-d" . dirvish-dwim)
  ("C-c C-p" . dirvish-side)
  :custom
  (dirvish-default-layout '(1 0.2 0.4))
  (dirvish-attributes '(vc-state subtree-state file-size))
  ;; Only previews whose external tools are installed.
  (dirvish-preview-dispatchers '(video pdf))
  (dirvish-side-width 35)
  (dirvish-side-attributes '(vc-state subtree-state))
  (dirvish-side-auto-expand t)
  (dirvish-quick-access-entries
   '(("h" "~/" "Home")
     ("c" "~/.config" "Config")
     ("e" "~/.config/emacs" "Emacs config")
     ("d" "~/Downloads" "Downloads")))
  :config
  (dirvish-override-dired-mode)
  ;; Disabled: causes constant project switching in the side panel.
  (dirvish-side-follow-mode -1)
  (define-key dired-mode-map (kbd "TAB") #'dirvish-subtree-toggle)
  (define-key dired-mode-map (kbd "<backtab>") #'dirvish-subtree-clear))

(my-leader
 '(("o p" . dirvish-side)
   ("o D" . dirvish)
   ("o d" . dirvish-dwim)
   ("o -" . dired-up-directory)
   ("o q" . dirvish-quick-access)
   ("o G" . dirvish-emerge-menu)))

(use-package dired-open
  :ensure t
  :commands (dired-open dired-open-xdg dired-open-browser dired-open-emacs))

;;; ### Project list

;; Switching a project opens its dired (dotfiles behaviour).
(with-eval-after-load 'project
  (setq project-switch-commands
        '((project-dired "Dired")
          (project-find-file "Find file")
          (project-find-regexp "Find regexp")
          (project-find-dir "Find directory")
          (project-vc-dir "VC-Dir")
          (project-eshell "Eshell"))))

(defvar my/project-list-buffer "*Projects*"
  "Buffer used by `my/project-list'.")

(define-derived-mode my/projects-mode tabulated-list-mode "Projects"
  "Major mode listing the projects `project' remembers.
\\<my/projects-mode-map>RET switches to the project on this line,
d forgets it, g refreshes the list."
  (setq tabulated-list-format [("Project" 0 t)]
        tabulated-list-padding 2)
  (add-hook 'tabulated-list-revert-hook #'my/projects--refresh nil t)
  (tabulated-list-init-header))

(defun my/projects--refresh ()
  "Fill the table with the known project roots."
  (setq tabulated-list-entries
        (mapcar (lambda (root) (list root (vector root)))
                (sort (copy-sequence (project-known-project-roots)) #'string<))))

(defun my/project-list ()
  "List the projects `project' remembers."
  (interactive)
  (let ((buffer (get-buffer-create my/project-list-buffer)))
    (with-current-buffer buffer
      (my/projects-mode)
      (tabulated-list-revert))
    (pop-to-buffer buffer)))

(defun my/projects-open ()
  "Switch to the project on the current line."
  (interactive)
  (let ((root (tabulated-list-get-id)))
    (unless root (user-error "No project on this line"))
    (project-switch-project root)))

(defun my/projects-forget ()
  "Forget the project on the current line."
  (interactive)
  (let ((root (tabulated-list-get-id)))
    (unless root (user-error "No project on this line"))
    (project-forget-project root)
    (tabulated-list-revert)))

(define-key my/projects-mode-map (kbd "RET") #'my/projects-open)
(define-key my/projects-mode-map (kbd "d") #'my/projects-forget)
(define-key my/projects-mode-map (kbd "a") #'project-remember-project)
(define-key my/projects-mode-map (kbd "g") #'tabulated-list-revert)

;; casual-dired is provided by the "casual" package in nixpkgs/MELPA.
(use-package casual-dired
  :ensure casual
  :after dired
  :bind (:map dired-mode-map
              ("C-o" . casual-dired-tmenu)))

(provide 'my-dired)
;;; my-dired.el ends here
