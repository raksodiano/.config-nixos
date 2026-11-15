;;; secrets.el -*- lexical-binding: t; -*-
;;; secrets.el --- Central credential directory (~/.secrets)

;;; Commentary:
;; Shortcuts for the central credential dir; keys come from ~/.secrets/ via auth-source
;; (early-init.el registers it). One file per service; `machine' selects the entry.
;; .gpg files encrypt via EPA.

;;; Code:

(defconst my/secrets-dir (expand-file-name ".secrets" "~")
  "Directory holding every credential used inside Emacs.")

(defun my/secrets-open ()
  "Browse the credential directory."
  (interactive)
  (dired my/secrets-dir))

(defun my/secrets-add (service host user)
  "Append a credential for HOST and USER to SERVICE in `my/secrets-dir'.
SERVICE is a file name inside the directory (llm, irc, xmpp, ...);
typing a name that does not exist yet creates it. The password is
prompted for without echoing. Saving a file whose name ends in .gpg
encrypts it via EPA."
  (interactive
   (let* ((files (directory-files my/secrets-dir nil "^[^.]"))
          (service (completing-read "Service file (existing or new): " files))
          (host (read-string "Host (machine): "))
          (user (read-string "Login: ")))
     (list service host user)))
  (let ((path (expand-file-name service my/secrets-dir))
        (secret (read-passwd (format "Password for %s@%s: " user host))))
    (with-temp-buffer
      (when (file-readable-p path)
        (insert-file-contents path))
      (goto-char (point-max))
      (unless (bolp) (insert "\n"))
      (insert (format "machine %s login %s password %s\n" host user secret))
      (write-region (point-min) (point-max) path))
    ;; `auth-sources' is fixed at startup; register it so the key works now.
    (add-to-list 'auth-sources path)
    (auth-source-forget host)
    (message "Credential for %s@%s added to %s" user host path)))

(my-leader
 '(("o C" . my/secrets-open)
   ("o A" . my/secrets-add)))

(provide 'my-secrets)
;;; secrets.el ends here
