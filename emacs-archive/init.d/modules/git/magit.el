;;; my-magit.el -*- lexical-binding: t; -*-
;;; my-magit.el --- Magit and diff tooling  -*- lexical-binding: t; -*-
;;; Phase 1 of the migration.

;;; Commentary:
;; Ported from Doom's (magit +forge); glab recipe dropped; forge via magit-auth-oauth.

;;; Code:

(use-package magit
  :bind (("C-c g" . magit-status)
         ("C-c C-g" . magit-dispatch))
  :custom
  (magit-refresh-status-buffer t)
  (magit-blame-time-format "%F %H:%M")
  :config
  ;; Refresh every magit buffer after any VCS operation, as in config.el.
  (dolist (hook '(magit-post-push-hook
                  magit-post-commit-hook
                  magit-post-merge-hook
                  magit-post-checkout-hook
                  magit-post-fetch-hook))
    (add-hook hook #'magit-refresh-all))
  (custom-set-faces
   '(magit-blame-hash ((t (:foreground "#7F7F7F"))))))

;; Side-by-side diffs through git-delta; diff buffers only.
(use-package magit-delta
  :hook (magit-diff-mode . my/magit-delta-maybe-enable)
  :config
  (setq magit-delta-default-options
        '("--side-by-side" "--line-numbers" "--navigate"))
  (defun my/magit-delta-maybe-enable ()
    "Enable `magit-delta-mode' when the delta binary is present."
    (when (executable-find "delta")
      (magit-delta-mode +1))))

;; Disable delta on very large diffs (config.el).
(defcustom dan/magit-delta-point-max 50000
  "Maximum diff buffer size `magit-delta' will process."
  :group 'magit-delta
  :type 'natnum)

(advice-add 'magit-delta-call-delta-and-convert-ansi-escape-sequences
            :around
            (lambda (orig-fun &rest args)
              "Disable delta if the buffer is too large."
              (if (<= (point-max) dan/magit-delta-point-max)
                  (apply orig-fun args)
                (magit-delta-mode -1))))

;;; ### Version control interface

;; Doom's (vc-gutter +pretty). vc-git is built into Emacs and registers
;; itself through `vc-handled-backends'; there is no minor mode to globalise.
(eval-after-load 'vc-git
  (lambda ()
    (add-to-list 'vc-handled-backends 'Git)))

(provide 'my-magit)
;;; my-magit.el ends here