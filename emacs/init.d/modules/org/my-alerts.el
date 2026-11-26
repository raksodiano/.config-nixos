;;; my-alerts.el -*- lexical-binding: t; -*-
;;; my-alerts.el --- Org alerts (split out of Doom's my-org.el)

;;; Code:

(my/create-directories)

(defun my-sound-file (name)
  (expand-file-name (concat "sounds/" name) my/assets-dir))

(defvar my/sounds-dir (expand-file-name "sounds/" my/assets-dir)
  "Directory containing notification sound files.")

(defvar my/sound-files
  (list (cons 'urgent (my-sound-file "alarm-clock-elapsed.wav"))
        (cons 'high (my-sound-file "window-attention.wav"))
        (cons 'medium (my-sound-file "dialog-warning.wav"))
        (cons 'low (my-sound-file "dialog-information.wav"))
        (cons 'normal (my-sound-file "bell.wav"))
        (cons 'moderate (my-sound-file "message-new-instant.wav")))
  "Sound files mapped by severity level.")

(defun my/get-org-item-severity ()
  "Get severity from current org item property."
  (let ((sev-str (org-entry-get (point) "NOTIFY_SEVERITY" t)))
    (when sev-str (intern sev-str))))

(defun my/play-sound-by-severity (_severity)
  "Sonidos deshabilitados por ahora."
  nil)

(defun my/play-notification-sound (severity)
  "Play notification sound with SEVERITY."
  (message "Calling play-notification-sound with severity: %s" severity)
  (my/play-sound-by-severity severity))

;; alert is on MELPA.
(use-package alert
  :ensure t)

;; org-alert is vendored in init.d/org/vendor (not on ELPA/MELPA).
;; Deferred: enabling on org load scanned all org-agenda-files immediately.
(use-package org-alert
  :ensure nil
  :defer t
  :custom
  (org-alert-notify-cutoff 1)
  (org-alert-notify-after-event-cutoff 2)
  (org-alert-notification-title "Org Reminder")
  (org-alert-interval 60)
  (alert-default-style 'libnotify)
  :config
  (org-alert-enable))

(run-with-idle-timer 120 nil (lambda () (require 'org-alert)))

(defvar my/org-alert-notified (make-hash-table :test 'equal)
  "Alerta ya notificada en esta sesión, indexada por día/hora/título.")

(defvar my/org-alert-sounds-enabled nil
  "Si non-nil, reproduce sonido en la notificación inicial de org-alert.")

(defun my/org-alert-notification-key (head time)
  "Clave de deduplicación para una alerta de org-alert."
  (concat (format-time-string "%Y-%m-%d") "|" time "|" head))

(advice-add 'org-alert--dispatch :around
            (lambda (orig-fun &rest args)
              (let ((entry (ignore-errors (org-alert--parse-entry))))
                (if (not entry)
                    (apply orig-fun args)
                  (let ((head (nth 0 entry))
                        (time (nth 1 entry))
                        (cutoff (nth 2 entry)))
                    (if time
                        (if (and (org-alert--check-time time cutoff)
                                 (not (gethash (my/org-alert-notification-key head time)
                                               my/org-alert-notified)))
                            (progn
                              (puthash (my/org-alert-notification-key head time) t
                                       my/org-alert-notified)
                              (apply orig-fun args)
                              (when my/org-alert-sounds-enabled
                                (my/play-sound-by-severity 'high)))
                          (unless (gethash (my/org-alert-notification-key head time)
                                           my/org-alert-notified)
                            ;; Fuera de ventana o aún no notificado: dejar pasar sin sonido extra.
                            (apply orig-fun args)))
                      ;; Entrada sin hora: notificar solo una vez.
                      (let ((key (my/org-alert-notification-key head "no-time")))
                        (if (gethash key my/org-alert-notified)
                            nil
                          (puthash key t my/org-alert-notified)
                          (apply orig-fun args)
                          (when my/org-alert-sounds-enabled
                            (my/play-sound-by-severity 'high))))))))))

;; Notify on org-to-PDF export.
(defun my/org-export-pdf-alert (&rest _)
  (alert "Org to PDF export completed"
         :title "Org Export" :severity 'normal))

(with-eval-after-load 'ox-latex
  (advice-add 'org-latex-export-to-pdf :after #'my/org-export-pdf-alert))

(provide 'my-org-alerts)
;;; my-alerts.el ends here
