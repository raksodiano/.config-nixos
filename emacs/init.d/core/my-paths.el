;;; my-paths.el -*- lexical-binding: t; -*-
;;; my-paths.el --- Keep ALL state out of the config directory

;;; Commentary:
;; Pins every package/state directory to XDG locations. Loaded by
;; early-init.el (normal startup) and again by init.el as a safety net
;; for launch modes where early-init does not run (batch, -q, -l, or a
;; broken early-init) — in those cases Emacs defaults
;; `user-emacs-directory' to ~/.config/emacs/, which is this repo.
;; Must stay dependency-free: no requires, no hooks, no package loads.
;; Creating the target directories is intentional and idempotent.

;;; Code:

(defvar my/emacs-data
  (expand-file-name "emacs" (or (getenv "XDG_DATA_HOME")
                                (expand-file-name "~/.local/share")))
  "XDG data dir for packages and persistent state.")

(defvar my/emacs-cache
  (expand-file-name "emacs" (or (getenv "XDG_CACHE_HOME")
                                (expand-file-name "~/.cache")))
  "XDG cache dir for transient state.")

(setq user-emacs-directory (file-name-as-directory my/emacs-data)
      package-user-dir (expand-file-name "elpa" my/emacs-data)
      package-gnupghome-dir (expand-file-name "elpa/gnupg" my/emacs-data)
      package-quickstart-file (expand-file-name "package-quickstart.el" my/emacs-data)
      ;; State files that default to `locate-user-emacs-file'.
      recentf-save-file (expand-file-name "recentf" my/emacs-data)
      savehist-file (expand-file-name "history" my/emacs-data)
      save-place-file (expand-file-name "places" my/emacs-data)
      bookmark-default-file (expand-file-name "bookmarks" my/emacs-data)
      elfeed-db-directory (expand-file-name "elfeed" my/emacs-data)
      url-configuration-directory (expand-file-name "url" my/emacs-data)
      url-cache-directory (expand-file-name "url/cache" my/emacs-cache)
      ;; Writable native-comp cache first, then the Nix store.
      native-comp-eln-load-path
      (cons (expand-file-name "eln-cache" my/emacs-cache)
            (seq-remove (lambda (dir)
                          (string-prefix-p (expand-file-name "~/.config/emacs/") dir))
                        native-comp-eln-load-path))
      ;; Auto-save bookkeeping goes to the cache, never the repo.
      auto-save-list-file-prefix
      (expand-file-name "auto-save-list/.saves-" my/emacs-cache)
      tramp-persistency-file-name (expand-file-name "tramp" my/emacs-cache)
      org-persist-directory (expand-file-name "org-persist" my/emacs-cache)
      ;; Temp files created while visiting/editing (backups, auto-saves,
      ;; lock files) must never land next to the visited file in the repo;
      ;; redirect them all under the XDG cache.
      backup-directory-alist `(("." . ,(expand-file-name "backups" my/emacs-cache)))
      auto-save-file-name-transforms
      (append auto-save-file-name-transforms
              `((".*" ,(expand-file-name "auto-save/" my/emacs-cache) t)))
      lock-file-name-transforms
      `((".*" ,(expand-file-name "locks/" my/emacs-cache) t))
      temporary-file-directory (expand-file-name "tmp" my/emacs-cache))

(dolist (dir (list (expand-file-name "elpa" my/emacs-data)
                   (expand-file-name "eln-cache" my/emacs-cache)
                   (expand-file-name "auto-save-list" my/emacs-cache)
                   (expand-file-name "backups" my/emacs-cache)
                   (expand-file-name "auto-save" my/emacs-cache)
                   (expand-file-name "locks" my/emacs-cache)
                   (expand-file-name "tmp" my/emacs-cache)))
  (condition-case nil (make-directory dir t) (error nil)))

(provide 'my-paths)
;;; my-paths.el ends here
