;;; my-jabber.el -*- lexical-binding: t; -*-
;;; my-jabber.el --- XMPP (Jabber) client  -*- lexical-binding: t; -*-

;;; Commentary:
;; Jabber.el for XMPP chat. Accounts and passwords are read from
;; ~/.secrets/xmpp (or xmpp.gpg) via auth-source/netrc format:
;;   machine example.org login user password secret

;;; Code:

;; Prefer the manually installed jabber package (which contains the
;; compiled jabber-omemo-core.so) over the Nix store copy, which ships
;; without the native OMEMO module.
(let ((user-jabber-dir (car (file-expand-wildcards
                             (expand-file-name "elpa/jabber-*" my/emacs-data)))))
  (when (and user-jabber-dir (file-directory-p user-jabber-dir))
    (when (featurep 'jabber)
      (ignore-errors (unload-feature 'jabber t)))
    (when (featurep 'jabber-omemo)
      (ignore-errors (unload-feature 'jabber-omemo t)))
    (add-to-list 'load-path user-jabber-dir)
    (when (boundp 'jabber-omemo--available)
      (setq jabber-omemo--available nil))))

(defconst my/jabber-secrets-files
  (list (expand-file-name "xmpp" (expand-file-name ".secrets" "~"))
        (expand-file-name "xmpp.gpg" (expand-file-name ".secrets" "~")))
  "Secret files used to build `jabber-account-list'.")

(defun my/jabber-accounts-from-secrets ()
  "Build jabber accounts from `my/jabber-secrets-files'."
  (require 'auth-source)
  (let (accounts)
    (dolist (file my/jabber-secrets-files)
      (when (file-readable-p file)
        (dolist (entry (auth-source-netrc-parse file))
          (let ((host (alist-get 'machine entry))
                (user (alist-get 'login entry)))
            (when (and host user
                       (not (string-prefix-p "DEFAULT" host))
                       (not (eq host t))
                       (not (eq user t)))
              (push (list (format "%s@%s" user host)) accounts))))))
    (nreverse (delete-dups accounts))))

(use-package jabber
  :ensure nil
  :defer t
  :commands (jabber-connect-all jabber-disconnect jabber-chat-with)
  :init
  (my-leader
   '(("o j" . jabber-connect-all)))
  :config
  (setq jabber-history-enabled nil
        jabber-use-global-history nil
        jabber-backlog-number 40
        jabber-backlog-days 30
        jabber-show-offline-contacts nil
        jabber-chat-default-encryption 'omemo
        jabber-db-path (expand-file-name "jabber/jabber.db" my/emacs-data)
        jabber-history-dir (expand-file-name "jabber/history" my/emacs-data)
        jabber-global-history-filename
        (expand-file-name "jabber/global-message-log" my/emacs-data)
        jabber-avatar-cache-directory
        (expand-file-name "jabber/avatars" my/emacs-cache))

  (defun my/jabber-refresh-accounts-a (orig &rest args)
    "Refresh `jabber-account-list' from secrets before connecting."
    (setq jabber-account-list (or (my/jabber-accounts-from-secrets)
                                  jabber-account-list))
    (apply orig args))

  (advice-add 'jabber-connect-all :around #'my/jabber-refresh-accounts-a)
  (setq jabber-account-list (or (my/jabber-accounts-from-secrets)
                                (and (boundp 'jabber-account-list) jabber-account-list)))

  ;; Resolve passwords from auth-source (~/.secrets/), matching by JID.
  (defun my/jabber-read-password-a (orig bare-jid)
    "Try auth-source for BARE-JID before prompting."
    (let* ((parts (split-string bare-jid "@"))
           (user (car parts))
           (host (cadr parts))
           (found (or (car (auth-source-search :host host :user user :max 1))
                      (car (auth-source-search :user bare-jid :max 1))))
           (secret (and found (plist-get found :secret))))
      (or (if (functionp secret) (funcall secret) secret)
          (funcall orig bare-jid))))

  (advice-add 'jabber-read-password :around #'my/jabber-read-password-a))

(provide 'my-jabber)
;;; my-jabber.el ends here
