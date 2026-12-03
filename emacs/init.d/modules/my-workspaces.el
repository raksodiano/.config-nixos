;;; my-workspaces.el -*- lexical-binding: t; -*-
;;; my-workspaces.el --- Workspaces with persp-mode (Doom-compatible bindings)

;;; Code:

(eval-when-compile (require 'persp-mode nil t))

(defvar main-workspace "main"
  "Primary workspace, created at startup when missing.")

(defvar workspaces-data-file "_workspaces"
  "Basename of the file where `save' stores workspaces.")

(defvar last-workspace main-workspace
  "Previously active workspace, used by `other'.")

(use-package persp-mode
  :ensure t
  :custom
  (persp-save-dir (file-name-as-directory
                   (expand-file-name "persp-confs" my/emacs-data)))
  :config
  (unless (file-directory-p persp-save-dir)
    (make-directory persp-save-dir t))
  (setq persp-autokill-buffer-on-remove 'kill-weak
        persp-reset-windows-on-nil-window-conf nil
        persp-auto-save-fname "autosave"
        persp-auto-save-opt (if noninteractive 0 1)
        persp-auto-resume-time 0
        persp-set-last-persp-for-new-frames t
        persp-switch-to-added-buffer nil
        persp-kill-foreign-buffer-behaviour 'kill
        persp-remove-buffers-from-nil-persp-behaviour nil
        ;; Auto-clean auto-created workspaces; new frames get their own
        ;; workspace so each frame maps to a perspective.
        persp-autokill-persp-when-removed-last-buffer 'kill-auto
        persp-init-new-frame-behaviour-override 'auto-temp
        persp-emacsclient-init-frame-behaviour-override -1
        persp-interactive-init-frame-behaviour-override -1)
  (customize-set-variable 'persp-keymap-prefix (kbd "C-c C-w"))

  (defun list-workspace-names ()
    "Return the names of the open workspaces, in display order."
    (cl-remove persp-nil-name (persp-names-current-frame-fast-ordered)
               :count 1))

  (defun workspace-exists-p (name)
    "Return non-nil when NAME is an open workspace."
    (member name (list-workspace-names)))

  (defun current-workspace-name ()
    "Return the name of the current workspace."
    (persp-name (persp-get-current)))

  (defun find-workspace (name &optional noerror)
    "Return the workspace named NAME."
    (cond ((perspective-p (persp-get-by-name name))
           (persp-get-by-name name))
          ((not noerror)
           (error "No workspace called '%s' was found" name))))

  (defun workspace-buffers (&optional workspace)
    "Return the buffers belonging to WORKSPACE."
    (let ((persp (or workspace (persp-get-current))))
      (if (perspective-p persp)
          (persp-buffers persp)
        (buffer-list))))

  ;;; Buffer navigation

  (defun my/switch-buffer (n)
    "Switch N buffers forward in the current workspace."
    (interactive "p")
    (let ((members (seq-filter #'buffer-live-p (workspace-buffers))))
      (cond
       ((null members) (user-error "No buffers in this workspace"))
       ((null (cdr members)) (user-error "No other buffers in this workspace"))
       (t
        (let ((pred (frame-parameter nil 'buffer-predicate)))
          (unwind-protect
              (progn
                (set-frame-parameter nil 'buffer-predicate
                                     (lambda (buf) (memq buf members)))
                (dotimes (_ (abs n))
                  (if (< n 0) (previous-buffer 1 t) (next-buffer 1 t))))
            (set-frame-parameter nil 'buffer-predicate pred)))))))

  (defun my/next-buffer (&optional n)
    "Switch N buffers forward."
    (interactive "p")
    (my/switch-buffer (or n 1)))

  (defun my/previous-buffer (&optional n)
    "Switch N buffers backward."
    (interactive "p")
    (my/switch-buffer (- (or n 1))))

  (defun add-buffer-to-workspace (buffer &optional workspace)
    "Add BUFFER to WORKSPACE."
    (when (and persp-mode (buffer-live-p buffer))
      (let ((persp (or workspace (persp-get-current))))
        (when (perspective-p persp)
          (persp-add-buffer buffer persp nil nil)))))

  (defun next-workspace-id ()
    "Return the next unused numeric workspace id."
    (or (cl-loop for name in (list-workspace-names)
                 when (string-match-p "\\`#[0-9]+\\'" name)
                 maximize (string-to-number (substring name 1)) into max
                 finally return (and max (1+ max)))
        1))

  ;;; Display

  (defface workspace-tab-selected-face '((t :inherit highlight))
    "Face for the current workspace."
    :group 'persp-mode)

  (defface workspace-tab-face '((t :inherit default))
    "Face for the other workspaces."
    :group 'persp-mode)

  (defun workspace-tabline (&optional names)
    "Return the workspace tab line for NAMES."
    (let ((names (or names (list-workspace-names)))
          (current (current-workspace-name)))
      (mapconcat
       #'identity
       (cl-loop for name in names
                for index from 1
                collect (propertize (format " [%d] %s " index name)
                                    'face (if (equal name current)
                                              'workspace-tab-selected-face
                                            'workspace-tab-face)))
       " ")))

  (defun workspace-message (text &optional type)
    "Show TEXT after the workspace tab line."
    (message "%s%s"
             (workspace-tabline)
             (propertize (format " | %s" text)
                         'face (pcase type
                                 ('error 'error)
                                 ('warning 'warning)
                                 ('success 'success)
                                 (_ 'font-lock-comment-face)))))

  (defun display ()
    "Display the open workspaces in the echo area."
    (interactive)
    (let ((message-log-max nil))
      (message "%s" (workspace-tabline))))

  ;;; Switching and lifecycle

  (defun my/workspace-frame-for (name)
    "Return a live frame showing workspace NAME, or nil."
    (let ((persp (find-workspace name t)))
      (when (perspective-p persp)
        (cl-find-if (lambda (f)
                      (and (frame-live-p f)
                           (not (eq f (selected-frame)))))
                    (persp-frames-with-persp persp)))))

  (defun switch-workspace (name &optional auto-create-p)
    "Switch to workspace named NAME.
If another frame already shows NAME, select that frame. Otherwise switch
the current frame to NAME."
    (unless (workspace-exists-p name)
      (if auto-create-p
          (new name)
        (user-error "%s is not an available workspace" name)))
    (let ((old-name (current-workspace-name)))
      (unless (equal old-name name)
        (when (and (not (equal old-name persp-nil-name))
                   (workspace-exists-p old-name))
          (setq last-workspace old-name))
        (let ((frame (my/workspace-frame-for name)))
          (if frame
              (progn
                (select-frame-set-input-focus frame)
                (persp-frame-switch name frame))
            (persp-frame-switch name))))
      (equal (current-workspace-name) name)))

  (defun new (&optional name clone-p)
    "Create and switch to a new workspace named NAME.
When a frame is already showing a workspace, open the new workspace in
its own frame so each workspace has a dedicated frame."
    (interactive (list nil current-prefix-arg))
    (unless name (setq name (format "#%s" (next-workspace-id))))
    (when (workspace-exists-p name)
      (user-error "A workspace named '%s' already exists" name))
    (let* ((current (current-workspace-name))
           (use-new-frame (and (not (equal current persp-nil-name))
                               (workspace-exists-p current)
                               (cl-some (lambda (f)
                                          (frame-live-p f))
                                        (persp-frame-list-without-daemon))))
           (target-frame (if use-new-frame (make-frame) (selected-frame))))
      (with-selected-frame target-frame
        (if clone-p
            (progn
              (persp-copy name 'no-switch)
              (persp-frame-switch name))
          (let ((persp (persp-add-new name)))
            (persp-frame-switch name)
            (delete-other-windows)
            (let ((scratch (get-buffer-create "*scratch*")))
              (switch-to-buffer scratch)
              (persp-add-buffer scratch persp))))
        (when (and (not (equal current persp-nil-name))
                   (workspace-exists-p current))
          (setq last-workspace current)))
      (when use-new-frame
        (select-frame-set-input-focus target-frame)))
    (display)
    name)

  (defun new-named (name)
    "Create and switch to a new workspace called NAME."
    (interactive "sWorkspace name: ")
    (new name))

  (defun open-in-frame (&optional name)
    "Open workspace NAME in its own frame.
If NAME is omitted, prompt for an existing workspace. This ensures a
one-frame-per-workspace workflow."
    (interactive
     (list (completing-read "Open workspace in frame: "
                            (list-workspace-names))))
    (let ((name (or name (current-workspace-name))))
      (unless (workspace-exists-p name)
        (user-error "%s is not an available workspace" name))
      (let ((frame (my/workspace-frame-for name)))
        (if frame
            (progn
              (select-frame-set-input-focus frame)
              (persp-frame-switch name frame))
          (let ((new-frame (make-frame)))
            (select-frame-set-input-focus new-frame)
            (persp-frame-switch name new-frame))))
      (display)
      name))

  (defun open-all-in-frames ()
    "Open a dedicated frame for every workspace that lacks one."
    (interactive)
    (dolist (name (list-workspace-names))
      (unless (cl-some (lambda (f)
                         (and (frame-live-p f)
                              (equal (persp-name (persp-of-frame f)) name)))
                       (persp-frame-list-without-daemon))
        (let ((frame (make-frame)))
          (with-selected-frame frame
            (persp-frame-switch name frame)))))
    (display)
    (workspace-message "Opened frames for all workspaces" 'success))

  (defun open-project-in-frame ()
    "Open a project in its own workspace/frame."
    (interactive)
    (let* ((dir (project-prompt-project-dir))
           (name (file-name-nondirectory (directory-file-name dir))))
      (unless (workspace-exists-p name)
        (new name))
      (switch-workspace name)
      (let ((default-directory dir))
        (project-switch-project dir))))

  (defun rename (name new-name)
    "Rename workspace NAME to NEW-NAME."
    (interactive
     (let ((current (current-workspace-name)))
       (list current
             (read-string (format "Rename workspace '%s' to: " current)
                          current))))
    (when (equal name persp-nil-name)
      (user-error "Can't rename the '%s' workspace" persp-nil-name))
    (when (equal name new-name)
      (user-error "Workspace is already named '%s'" name))
    (when (workspace-exists-p new-name)
      (user-error "A workspace named '%s' already exists" new-name))
    (let ((old (persp-rename new-name (find-workspace name))))
      (unless old
        (user-error "Couldn't rename workspace '%s'" name))
      (when (equal last-workspace name)
        (setq last-workspace new-name))
      (workspace-message
       (format "Renamed '%s' to '%s'" old new-name) 'success)
      old))

  (defun kill (workspace &optional inhibit-kill-p)
    "Kill WORKSPACE.
If the workspace had a dedicated frame, delete that frame unless it is
the last live frame."
    (interactive
     (list (if current-prefix-arg
               (completing-read "Kill workspace: " (list-workspace-names))
             (current-workspace-name))))
    (let* ((name (if (stringp workspace) workspace
                   (persp-name workspace)))
           (current (current-workspace-name))
           (names (list-workspace-names))
           (was-current (equal name current))
           (persp (find-workspace name t))
           (frames (if (perspective-p persp)
                       (cl-remove-if-not #'frame-live-p
                                         (persp-frames-with-persp persp))
                     nil))
           (dest (or (and (not (equal last-workspace name))
                          (workspace-exists-p last-workspace)
                          last-workspace)
                     (car (remove name names))
                     main-workspace)))
      (when (equal name persp-nil-name)
        (user-error "Can't kill the '%s' workspace" persp-nil-name))
      (unless (member name names)
        (user-error "Workspace '%s' doesn't exist" name))
      (when (and was-current (null (cdr names)))
        (user-error "Can't delete the last workspace"))
      (persp-kill name inhibit-kill-p)
      (when (equal last-workspace name)
        (setq last-workspace dest))
      (when was-current
        (switch-workspace dest t))
      (dolist (f frames)
        (when (and (frame-live-p f)
                   (> (length (frame-list)) 1))
          (delete-frame f)))
      (workspace-message (format "Deleted '%s' workspace" name)
                         'success)))

  (defun other ()
    "Switch to the previously active workspace."
    (interactive)
    (let ((current (current-workspace-name)))
      (switch-workspace
       (or (and (not (equal last-workspace current))
                (workspace-exists-p last-workspace)
                last-workspace)
           (car (remove current (list-workspace-names)))
           main-workspace)
       t)))

  (defun cycle (n)
    "Cycle N workspaces to the right; a negative N cycles to the left."
    (interactive (list 1))
    (let* ((names (list-workspace-names))
           (current (current-workspace-name))
           (count (length names)))
      (when (equal current persp-nil-name)
        (switch-workspace main-workspace t)
        (setq names (list-workspace-names)
              current main-workspace
              count (length names)))
      (when (< count 2)
        (user-error "No other workspaces"))
      (let* ((index (or (cl-position current names :test #'equal) 0))
             (dest (nth (% (+ index n count) count) names)))
        (switch-workspace dest)
        (display))))

  (defun switch-right (&optional n)
    "Cycle N workspaces to the right."
    (interactive "p")
    (cycle (or n 1)))

  (defun switch-left (&optional n)
    "Cycle N workspaces to the left."
    (interactive "p")
    (cycle (- (or n 1))))

  (defun switch-to (index)
    "Switch to the workspace at INDEX, counted from zero."
    (interactive (list (or current-prefix-arg
                           (completing-read "Switch to workspace: "
                                            (list-workspace-names)))))
    (when (and (stringp index)
               (string-match-p "\\`[0-9]+\\'" index))
      (setq index (string-to-number index)))
    (let ((names (list-workspace-names)))
      (cond
       ((numberp index)
        (let ((dest (nth index names)))
          (unless dest (user-error "No workspace at #%s" (1+ index)))
          (switch-workspace dest)))
       ((stringp index)
        (switch-workspace index t))
       (t
        (user-error "Not a valid index: %s" index)))))

  (dotimes (i 9)
    (defalias (intern (format "switch-to-%d" i))
      (lambda () (interactive) (switch-to i))
      (format "Switch to workspace #%d." (1+ i))))

  (defun switch-to-final ()
    "Switch to the last workspace."
    (interactive)
    (switch-workspace (car (last (list-workspace-names)))))

  ;;; Persistence

  (defun workspaces-data-file-path ()
    "Return the file where saved workspaces are stored."
    (expand-file-name workspaces-data-file persp-save-dir))

  (defun session-file-path ()
    "Return the file used by the session save/load commands."
    (expand-file-name persp-auto-save-fname persp-save-dir))

  (defun save (name)
    "Save the open workspace NAME."
    (interactive
     (list (if current-prefix-arg
               (current-workspace-name)
             (completing-read "Save workspace: " (list-workspace-names)))))
    (unless (workspace-exists-p name)
      (user-error "'%s' is not an open workspace" name))
    (let ((file (workspaces-data-file-path)))
      (persp-save-to-file-by-names file *persp-hash* (list name) t)
      (if (member name (persp-list-persp-names-in-file file))
          (workspace-message (format "'%s' workspace saved" name) 'success)
        (user-error "Couldn't save workspace '%s'" name))))

  (defun open (name)
    "Load the saved workspace NAME and switch to it."
    (interactive
     (list (completing-read
            "Load workspace: "
            (persp-list-persp-names-in-file (workspaces-data-file-path)))))
    (when (workspace-exists-p name)
      (user-error "A workspace named '%s' already exists" name))
    (persp-load-from-file-by-names (workspaces-data-file-path)
                                   *persp-hash* (list name))
    (unless (workspace-exists-p name)
      (user-error "Couldn't load workspace '%s'" name))
    (switch-workspace name)
    (workspace-message (format "Loaded '%s' workspace" name) 'success))

  (defun discard (name)
    "Delete the saved workspace NAME from the workspaces data file."
    (interactive
     (list (completing-read
            "Delete saved workspace: "
            (persp-list-persp-names-in-file (workspaces-data-file-path)))))
    (let* ((file (workspaces-data-file-path))
           (savelist (persp-savelist-from-savefile file)))
      (unless (and savelist
                   (member name (persp-list-persp-names-in-file file savelist)))
        (user-error "Couldn't find saved workspace '%s'" name))
      (let* ((dispatch (persp-dispatch-loadf-version
                        'persp-names-from-savelist savelist))
             (version (nth 2 dispatch))
             (saved-workspaces (nth 1 dispatch))
             (remaining (cl-remove-if
                         (lambda (saved)
                           (equal name (persp-name-from-savelist-0 saved)))
                         saved-workspaces)))
        (if remaining
            (persp-savelist-to-file
             (if (equal version "0")
                 remaining
               (cons (car savelist) remaining))
             file)
          (delete-file file))
        (workspace-message
         (format "Deleted saved '%s' workspace" name) 'success))))

  (defun save-session ()
    "Save every workspace and its layout to the session file."
    (interactive)
    (let ((file (session-file-path)))
      (persp-save-state-to-file file *persp-hash* nil)
      (workspace-message (format "Session saved to %s" file) 'success)))

  (defun load-session ()
    "Restore the workspaces and layouts from the session file."
    (interactive)
    (let ((file (session-file-path)))
      (unless (file-exists-p file)
        (user-error "No session file at %s" file))
      (persp-load-state-from-file file *persp-hash*)
      (ensure-main-workspace)
      (workspace-message (format "Session restored from %s" file)
                         'success)))

  (defun restore-last-session ()
    "Restore the last auto-saved session."
    (interactive)
    (load-session))

  (defun kill-session ()
    "Kill every workspace and its buffers, then start a fresh `main'."
    (interactive)
    (let ((persp-autokill-buffer-on-remove t))
      (dolist (name (list-workspace-names))
        (ignore-errors (persp-kill name)))
      (switch-workspace main-workspace t)
      (dolist (buffer (buffer-list))
        (when (and (not (eq buffer (current-buffer)))
                   (not (string-prefix-p " " (buffer-name buffer))))
          (ignore-errors (kill-buffer buffer)))))
    (workspace-message "Session cleared" 'success))

  ;;; Workspace-aware buffer navigation

  (defun buffers ()
    "Open ibuffer restricted to the workspace buffers."
    (interactive)
    (let ((names (mapcar #'buffer-name (workspace-buffers))))
      (ibuffer nil
               (format "*Ibuffer: %s*" (current-workspace-name))
               (list (cons 'predicate `(member (buffer-name) ',names))))))

  ;;; Startup and session hooks

  (defun ensure-main-workspace ()
    "Create main-workspace, hide the nil workspace, move frames to it."
    (when persp-mode
      (condition-case nil (setf (persp-hidden persp-nil-persp) t)
        (error nil))
      (unless (workspace-exists-p main-workspace)
        (persp-add-new main-workspace))
      (let ((target (or (and (workspace-exists-p main-workspace)
                             main-workspace)
                        (car (list-workspace-names)))))
        (when target
          (dolist (frame (persp-frame-list-without-daemon))
            (when (string= (persp-name (persp-of-frame frame))
                           persp-nil-name)
              (persp-frame-switch target frame)
              (let ((persp (find-workspace target))
                    (buffer (window-buffer (frame-selected-window frame))))
                (when (and persp (buffer-live-p buffer)
                           (not (persp-contain-buffer-p buffer persp)))
                  (persp-add-buffer buffer persp nil nil)))))))))

  (add-hook 'persp-mode-hook #'ensure-main-workspace)
  (add-hook 'persp-after-load-state-functions #'ensure-main-workspace)

  ;; Avoid persp's delete-other-windows warning on Emacs 30+.
  (defun my/persp-delete-other-windows--around (orig-fun &optional frame win)
    "Skip ORIG-FUN when the target window lives in another frame."
    (let ((target (or (and (window-live-p win) (window-frame win))
                      frame)))
      (if (and target
               (frame-live-p target)
               (not (eq target (selected-frame))))
          nil
        (funcall orig-fun frame win))))

  (advice-add 'persp-delete-other-windows :around
              #'my/persp-delete-other-windows--around)

  ;; Drop the predicate cache as soon as the buffer list changes.
  (add-hook 'buffer-list-update-hook
            (lambda () (setq persp-frame-buffer-predicate-buffer-list-cache nil)))

  (persp-mode +1))

;;; ### Workspace key bindings

(my-leader
 '(("TAB TAB" . display)
   ("TAB ."   . switch-to)
   ("TAB `"   . other)
   ("TAB n"   . new)
   ("TAB N"   . new-named)
   ("TAB f"   . open-in-frame)
   ("TAB F"   . open-all-in-frames)
   ("TAB p"   . open-project-in-frame)
   ("TAB l"   . open)
   ("TAB s"   . save)
   ("TAB x"   . kill-session)
   ("TAB d"   . kill)
   ("TAB D"   . discard)
   ("TAB r"   . rename)
   ("TAB R"   . restore-last-session)
   ("TAB ]"   . switch-right)
   ("TAB ["   . switch-left)
   ("TAB 1"   . switch-to-0)
   ("TAB 2"   . switch-to-1)
   ("TAB 3"   . switch-to-2)
   ("TAB 4"   . switch-to-3)
   ("TAB 5"   . switch-to-4)
   ("TAB 6"   . switch-to-5)
   ("TAB 7"   . switch-to-6)
   ("TAB 8"   . switch-to-7)
   ("TAB 9"   . switch-to-8)
   ("TAB 0"   . switch-to-final)
   (","       . persp-switch-to-buffer)
   ("<"       . switch-to-buffer)
   ("q s"     . save-session)
   ("q l"     . load-session)))

(dotimes (i 9)
  (global-set-key (kbd (format "M-%d" (1+ i)))
                  (intern (format "switch-to-%d" i))))
(global-set-key (kbd "M-0") #'switch-to-final)

;;; ### Saved buffers: ensure a trailing newline

(defun my-persp-autosave--add-breakline (&rest _args)
  "Append a newline to persisted buffers before they are saved."
  (let ((file (buffer-file-name)))
    (when (and file
               (/= (point-max) (point-min))
               (/= (char-after (1- (point-max))) ?\n)
               (string= (file-name-directory file)
                        (file-name-as-directory persp-save-dir)))
      (save-excursion
        (goto-char (point-max))
        (insert ?\n)))))

(advice-add 'basic-save-buffer :before #'my-persp-autosave--add-breakline)

(use-package bufler
  :ensure t
  :bind (("C-x C-b" . bufler)))

(provide 'my-workspaces)
;;; my-workspaces.el ends here
