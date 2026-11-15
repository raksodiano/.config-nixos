;;; docker.el -*- lexical-binding: t; -*-
;;; docker.el --- Docker containers, images and volumes from Emacs  -*- lexical-binding: t; -*-

;;; Commentary:
;; Transient menus over the docker CLI; compose optional (via docker compose).

;;; Code:

(use-package docker
  :commands (docker)
  :init
  ;; String keys work pre-load; only reference the symbol.
  (my-leader
   '(("d d" . docker))))

(provide 'my-docker)
;;; docker.el ends here
