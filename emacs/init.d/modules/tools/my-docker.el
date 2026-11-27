;;; my-docker.el -*- lexical-binding: t; -*-
;;; my-docker.el --- Docker containers, images and volumes from Emacs  -*- lexical-binding: t; -*-

;;; Commentary:
;; Container management via docker.el. Prefers Podman when available.

;;; Code:

(use-package docker
  :ensure t
  :commands (docker)
  :custom
  (docker-command (if (executable-find "podman") "podman" "docker"))
  (docker-compose-command (if (executable-find "podman-compose") "podman-compose" "docker-compose"))
  :init
  (my-leader
   '(("d d" . docker))))

(provide 'my-docker)
;;; my-docker.el ends here
