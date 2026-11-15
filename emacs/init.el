;;; init.el -*- lexical-binding: t; -*-

;;; Commentary:
;; Entry point. Loads init.d modules in order.

;;; Code:

(defvar my/config-directory
  (file-name-directory (or load-file-name buffer-file-name))
  "Directory holding this configuration.")

(defvar my/init-directory
  (expand-file-name "init.d" my/config-directory))

(dolist (module '("defaults" "ui" "completion" "org" "magit"))
  (load (expand-file-name module my/init-directory) nil t))

(provide 'init)
;;; init.el ends here
