;;; early-init.el -*- lexical-binding: t; -*-

;;; Commentary:
;; Runs before init.el. Clean UI, sane package archives, tuned GC.

;;; Code:

;; No chrome flash.
(menu-bar-mode -1)
(when (fboundp 'tool-bar-mode) (tool-bar-mode -1))
(when (fboundp 'scroll-bar-mode) (scroll-bar-mode -1))

;; Package dir outside ~/.emacs.d; no clash with stale installs.
(defvar my/emacs-data
  (expand-file-name "emacs" (or (getenv "XDG_DATA_HOME") "~/.local/share")))
(setq package-user-dir (expand-file-name "elpa" my/emacs-data)
      package-enable-at-startup nil)

;; GNU ELPA + nongnu + MELPA.
(require 'package)
(setq package-archives '(("gnu" . "https://elpa.gnu.org/packages/")
                         ("nongnu" . "https://elpa.nongnu.org/nongnu/")
                         ("melpa" . "https://melpa.org/packages/")))
(package-initialize)

(setq gc-cons-threshold (* 100 1024 1024)
      package-enable-at-startup nil)

(provide 'early-init)
;;; early-init.el ends here
