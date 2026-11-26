;;; my-dashboard.el -*- lexical-binding: t; -*-
;;; my-dashboard.el --- Dashboard banner, sections, buttons and jumps

;;; Code:

(use-package dashboard
  :ensure t
  :custom
  (dashboard-center-content t)
  (dashboard-show-shortcuts t)
  ;; All sections show five entries, agenda included.
  (dashboard-items '((projects . 5) (bookmarks . 5) (agenda . 5)))
  (dashboard-items-default-length 8)
  (dashboard-banner-logo-title
   (format "Welcome Home, %s." (or (getenv "USER") (user-login-name))))
  (dashboard-startup-banner
   (expand-file-name "assets/images/gnu_color.png" my/config-directory))
  (dashboard-startupify-list
   '(dashboard-insert-banner
     dashboard-insert-newline
     dashboard-insert-banner-title
     dashboard-insert-newline
     dashboard-insert-navigator
     dashboard-insert-newline
     dashboard-insert-items
     dashboard-insert-newline
     dashboard-insert-init-info
     dashboard-insert-newline
     dashboard-insert-footer))
  ;; Icons come from nerd-icons; hidden in terminal frames.
  (dashboard-set-heading-icons t)
  (dashboard-set-file-icons t)
  (dashboard-heading-shorcut-format "")
  (dashboard-item-names
   '(("Projects:" . "Projects: (p)")
     ("Agenda for today:" . "Agenda for today: (a)")
     ("Agenda for the coming week:" . "Agenda for the coming week: (a)")
     ("Bookmarks:" . "Bookmarks: (m)")))
  :config
  (dashboard-setup-startup-hook)

  ;; Release org buffers opened by the agenda widget after rendering.
  (setq dashboard-agenda-release-buffers t)

  ;;; ### Navigator buttons

  (setq dashboard-navigator-buttons
        `(((,(nerd-icons-mdicon "nf-md-note_plus_outline" :height 1.1 :v-adjust 0.0)
            "New note (n)" "Create or open a note"
            ,(lambda (&rest _) (call-interactively #'org-roam-node-find)))
           (,(nerd-icons-mdicon "nf-md-inbox_arrow_down" :height 1.1 :v-adjust 0.0)
            "Capture (c)" "Quick capture"
            ,(lambda (&rest _) (call-interactively #'org-capture)))
           (,(nerd-icons-mdicon "nf-md-notebook_edit_outline" :height 1.1 :v-adjust 0.0)
            "Journal (d)" "Today's journal entry"
            ,(lambda (&rest _) (call-interactively #'org-journal-new-entry)))
           (,(nerd-icons-mdicon "nf-md-magnify" :height 1.1 :v-adjust 0.0)
            "Search (s)" "Search all notes"
            ,(lambda (&rest _) (call-interactively #'deft)))
           (,(nerd-icons-mdicon "nf-md-rss" :height 1.1 :v-adjust 0.0)
            "Feeds (r)" "Read RSS feeds"
            ,(lambda (&rest _) (call-interactively #'elfeed))))))

  ;;; ### Workspace membership

  ;; dashboard switches buffers without registering with persp-mode, so it
  ;; would only belong to the hidden nil workspace.
  (defun add-dashboard-to-workspace (&rest _)
    "Add the dashboard buffer to the current workspace."
    (add-buffer-to-workspace (get-buffer dashboard-buffer-name)))
  (add-hook 'dashboard-after-initialize-hook #'add-dashboard-to-workspace)
  (advice-add 'dashboard-open :after #'add-dashboard-to-workspace)

  ;;; ### Section jumps

  ;; Jump commands work even when the section is empty.
  (defun my/dashboard-jump-to-section (label)
    "Move point to the dashboard section headed LABEL."
    (goto-char (point-min))
    (if (search-forward label nil t)
        (progn (forward-line 1) (back-to-indentation))
      (goto-char (point-min))))

  (defun my/dashboard-jump-to-projects ()
    "Jump to the dashboard Projects section."
    (interactive)
    (my/dashboard-jump-to-section "Projects:"))

  (defun my/dashboard-jump-to-bookmarks ()
    "Jump to the dashboard Bookmarks section."
    (interactive)
    (my/dashboard-jump-to-section "Bookmarks:"))

  (defun my/dashboard-jump-to-agenda ()
    "Jump to the dashboard Agenda section (week or day view)."
    (interactive)
    (goto-char (point-min))
    (if (or (search-forward "Agenda for the coming week:" nil t)
            (progn (goto-char (point-min))
                   (search-forward "Agenda for today:" nil t)))
        (progn (forward-line 1) (back-to-indentation))
      (goto-char (point-min))))

  (define-key dashboard-mode-map (kbd "p") #'my/dashboard-jump-to-projects)
  (define-key dashboard-mode-map (kbd "a") #'my/dashboard-jump-to-agenda)
  (define-key dashboard-mode-map (kbd "m") #'my/dashboard-jump-to-bookmarks)
  (define-key dashboard-mode-map (kbd "n") (lambda () (interactive) (call-interactively #'org-roam-node-find)))
  (define-key dashboard-mode-map (kbd "c") (lambda () (interactive) (call-interactively #'org-capture)))
  (define-key dashboard-mode-map (kbd "d") (lambda () (interactive) (call-interactively #'org-journal-new-entry)))
  (define-key dashboard-mode-map (kbd "s") (lambda () (interactive) (call-interactively #'deft)))
  (define-key dashboard-mode-map (kbd "r") (lambda () (interactive) (call-interactively #'elfeed)))
  (define-key dashboard-mode-map (kbd "h") #'widget-backward)
  (define-key dashboard-mode-map (kbd "l") #'widget-forward)
  (define-key dashboard-mode-map (kbd "j") #'widget-forward)
  (define-key dashboard-mode-map (kbd "k") #'widget-backward)

  ;; RET presses the widget at point; TAB cycles through them.
  (defun my/dashboard-press-button ()
    "Press the widget button at point, if any."
    (interactive)
    (let ((w (widget-at (point))))
      (if w
          (widget-button-press (point))
        (forward-line 1))))
  (define-key dashboard-mode-map (kbd "RET") #'my/dashboard-press-button)
  (define-key dashboard-mode-map (kbd "TAB") #'widget-forward)
  (define-key dashboard-mode-map (kbd "<backtab>") #'widget-backward))

;; Doom showed the dashboard instead of *scratch* on startup.
(setq inhibit-startup-screen t
      inhibit-splash-screen t
      initial-buffer-choice nil)

(defun my/show-dashboard-on-frame (&rest _)
  "Show the dashboard in the selected new frame."
  (when-let ((buf (get-buffer dashboard-buffer-name)))
    (switch-to-buffer buf)
    (run-with-idle-timer 0.8 nil #'dashboard-refresh-buffer)))

(add-hook 'server-after-make-frame-hook #'my/show-dashboard-on-frame)

(add-hook 'emacs-startup-hook
          (lambda ()
            (run-with-idle-timer 1 nil
                                (lambda ()
                                  (when (get-buffer dashboard-buffer-name)
                                    (dashboard-refresh-buffer))
                                  (let ((buf (get-buffer dashboard-buffer-name)))
                                    (when (buffer-live-p buf)
                                      (with-current-buffer buf
                                        (my/dashboard-jump-to-projects))))
                                  (alert "All systems are online. Your domain awaits, master raksodiano."
                                         :title "⚔ Welcome Back"
                                         :severity 'normal)
                                  (when (fboundp 'my/play-sound-by-severity)
                                    (my/play-sound-by-severity 'normal)))))
          t)

(provide 'my-dashboard)
;;; my-dashboard.el ends here
