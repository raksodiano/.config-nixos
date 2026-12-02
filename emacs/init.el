;;; init.el -*- lexical-binding: t; -*-

;;; Commentary:
;; Entry point. Loads init.d modules in order.

;;; Code:

;; Safety net: if early-init.el did not run (batch, -q, broken early-init),
;; state would default into this directory. Pin it to XDG again; idempotent.
(load (expand-file-name "init.d/core/my-paths.el"
                        (file-name-directory (or load-file-name buffer-file-name)))
      nil t)
;; Without early-init no one activates the installed packages; without this,
;; use-package would think everything is missing and try to reinstall it.
(require 'package)
(unless (bound-and-true-p package--initialized)
  (package-initialize))

(defvar my/config-directory
  (file-name-directory (or load-file-name buffer-file-name))
  "Directory holding this configuration.")

(defvar my/init-directory
  (expand-file-name "init.d" my/config-directory))

;;; Order: shared, then core, then modules; vendor after core.
(dolist (module '("core/my-shared"
                  "core/my-defaults"
                  "core/my-ui"
                  "core/my-completion"
                  "core/my-editing"
                  "core/my-doom"
                  "core/my-keys"
                  "modules/my-workspaces"
                  "modules/my-dired"
                  "modules/term/my-vterm"
                  "modules/tools/my-agents"
                  "modules/tools/my-gptel"
                  "modules/tools/my-eca"
                  "modules/git/my-magit"
                  "modules/feeds/my-elfeed"
                  "modules/comms/my-jabber"
                  "modules/my-langs"
                  "modules/media/my-books"
                  "modules/media/my-pdf"
                  "modules/tools/my-detached"
                  "modules/tools/my-keycast"
                  "modules/tools/my-docker"
                  "modules/tools/my-pass"
                  "modules/tools/my-secrets"
                  "modules/my-writing"
                  "modules/org/my-org"
                  "modules/org/my-capture"
                  "modules/org/my-journal"
                  "modules/org/my-typeset"
                  "modules/org/my-hugo"
                  "modules/org/my-roam"
                  "modules/org/my-writer"
                  "modules/org/my-slides"
                  "modules/org/my-super-agenda"
                  "modules/org/my-alerts"
                  "modules/org/my-pomodoro"
                  "modules/my-dashboard"))
  (load (expand-file-name module my/init-directory) nil t))

;; Handlers were disabled in early-init; re-enable them for the session.
(when (fboundp 'my/restore-file-name-handlers)
  (my/restore-file-name-handlers))

(provide 'init)
;;; init.el ends here
