;;; init.el -*- lexical-binding: t; -*-

;;; Commentary:
;; Entry point. Loads init.d modules in order.

;;; Code:

(defvar my/config-directory
  (file-name-directory (or load-file-name buffer-file-name))
  "Directory holding this configuration.")

(defvar my/init-directory
  (expand-file-name "init.d" my/config-directory))

;;; Order: shared, then core, then modules; vendor after core.
(dolist (module '("sharedx"
                  "core/defaultsx"
                  "core/uix"
                  "core/completionx"
                  "core/editingx"
                  "core/doomx"
                  "core/keysx"
                  "modules/workspacex"
                  "modules/diredx"
                  "modules/term/vtermx"
                  "modules/tools/agentsx"
                  "modules/git/magitx"
                  "modules/feeds/elfeedx"
                  "modules/langsx"
                  "modules/aicode"
                  "modules/media/booksx"
                  "modules/media/pdfx"
                  "modules/tools/detachedx"
                  "modules/tools/keycastx"
                  "modules/tools/dockerx"
                  "modules/tools/passx"
                  "modules/tools/secretsx"
                  "modules/writing/writingx"
                  "modules/org/orgx"
                  "modules/org/capturex"
                  "modules/org/journalx"
                  "modules/org/latex"
                  "modules/org/hugox"
                  "modules/org/roamx"
                  "modules/org/writerx"
                  "modules/org/slidesx"
                  "modules/org/super-agendax"
                  "modules/org/alertsx"
                  "modules/org/pomodorox"
                  "modules/dashboardx"))
  (load (expand-file-name module my/init-directory) nil t))

;; Handlers were disabled in early-init; re-enable them for the session.
(my/restore-file-name-handlers)

(provide 'init)
;;; init.el ends here
