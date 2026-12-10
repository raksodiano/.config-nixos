;;; my-doom.el --- Doom-style helpers for Evil -*- lexical-binding: t; -*-

;;; Commentary:
;; Custom motions/operators that complement Evil with Doom-like behavior.
;; Evil provides modal editing; this module keeps the existing custom
;; commands used by `my-keys.el'.

;;; Code:

(defun my/doom-forward-word-1 ()
  "Move to the beginning of the next word, Vim-style."
  (when (looking-at-p "\\w")
    (skip-syntax-forward "w_"))
  (skip-syntax-forward "^w_")
  (point))

(defun my/doom-backward-word-1 ()
  "Move to the beginning of the previous word, Vim-style."
  (skip-syntax-backward "^w_")
  (when (looking-at-p "\\w")
    (skip-syntax-backward "w_"))
  (point))

(defun my/doom-forward-word (&optional arg)
  "Move forward ARG words, Vim-style."
  (interactive "^p")
  (dotimes (_ (or arg 1))
    (my/doom-forward-word-1)))

(defun my/doom-backward-word (&optional arg)
  "Move backward ARG words, Vim-style."
  (interactive "^p")
  (dotimes (_ (or arg 1))
    (my/doom-backward-word-1)))

(defun my/doom-forward-WORD-1 ()
  "Move to the beginning of the next WORD, Vim-style."
  (when (looking-at-p "[^ \t\n]")
    (skip-chars-forward "^ \t\n"))
  (skip-chars-forward " \t\n")
  (point))

(defun my/doom-forward-WORD-end-1 ()
  "Move to the end of the next WORD, Vim-style."
  (when (looking-at-p "[ \t\n]")
    (skip-chars-forward " \t\n"))
  (skip-chars-forward "^ \t\n")
  (backward-char)
  (point))

(defun my/doom-backward-WORD-1 ()
  "Move to the beginning of the previous WORD, Vim-style."
  (skip-chars-backward " \t\n")
  (when (looking-back "[^ \t\n]" 1)
    (skip-chars-backward "^ \t\n"))
  (point))

(defun my/doom-forward-WORD (&optional arg)
  "Move forward ARG WORDs, Vim-style."
  (interactive "^p")
  (dotimes (_ (or arg 1))
    (my/doom-forward-WORD-1)))

(defun my/doom-forward-WORD-end (&optional arg)
  "Move forward ARG WORDs to the end, Vim-style."
  (interactive "^p")
  (dotimes (_ (or arg 1))
    (my/doom-forward-WORD-end-1)))

(defun my/doom-backward-WORD (&optional arg)
  "Move backward ARG WORDs, Vim-style."
  (interactive "^p")
  (dotimes (_ (or arg 1))
    (my/doom-backward-WORD-1)))

(defun my/doom-paste-after ()
  (interactive)
  (evil-paste-after 1))

(defun my/doom-first-nonblank ()
  "Move to the first non-whitespace character of the line."
  (interactive)
  (back-to-indentation))

(defun my/doom-replace-char ()
  "Replace the character under point with a character read from the minibuffer."
  (interactive)
  (when (< (point) (point-max))
    (delete-char 1)
    (insert (read-char "Replace with: "))))

(defun my/doom-open-below ()
  (interactive)
  (end-of-line)
  (newline-and-indent)
  (evil-insert-state 1))

(defun my/doom-open-above ()
  (interactive)
  (beginning-of-line)
  (newline)
  (previous-line)
  (indent-according-to-mode)
  (evil-insert-state 1))

(defun my/doom-append-line ()
  (interactive)
  (end-of-line)
  (evil-insert-state 1))

(defun my/doom-insert-line ()
  (interactive)
  (back-to-indentation)
  (evil-insert-state 1))

(defun my/doom-substitute ()
  (interactive)
  (if (use-region-p)
      (progn
        (kill-region (region-beginning) (region-end))
        (evil-insert-state 1))
    (delete-char 1)
    (evil-insert-state 1)))

(defun my/doom-join-line-no-space ()
  (interactive)
  (join-line)
  (delete-horizontal-space))

(defun my/doom-yank-to-eol ()
  (interactive)
  (kill-ring-save (point) (line-end-position)))

(defun my/doom-yank-line ()
  (interactive)
  (kill-ring-save (line-beginning-position) (line-end-position)))

(defun my/doom--toggle-char (char)
  (if (equal char (downcase char))
      (upcase char)
    (downcase char)))

(defun my/doom--map-chars (function begin end)
  "Replace every character in BEGIN..END with FUNCTION."
  (save-excursion
    (save-restriction
      (narrow-to-region begin end)
      (goto-char (point-min))
      (while (< (point) (point-max))
        (let* ((char (char-after (point)))
               (replacement (funcall function char)))
          (delete-char 1)
          (insert replacement))))))

(defun my/doom-lowercase ()
  (interactive)
  (if (use-region-p)
      (downcase-region (region-beginning) (region-end))
    (downcase-word 1)))

(defun my/doom-uppercase ()
  (interactive)
  (if (use-region-p)
      (upcase-region (region-beginning) (region-end))
    (upcase-word 1)))

(defun my/doom-toggle-case ()
  (interactive)
  (if (use-region-p)
      (my/doom--map-chars #'my/doom--toggle-char
                          (region-beginning) (region-end))
    (let ((bounds (bounds-of-thing-at-point 'word)))
      (when bounds
        (my/doom--map-chars #'my/doom--toggle-char
                            (car bounds) (cdr bounds))))))

(defun my/doom-match-paren ()
  (interactive)
  (cond
   ((looking-at-p "\\s)")
    (backward-sexp 1))
   ((looking-at-p "\\s(")
    (forward-sexp 1))
   ((nth 1 (syntax-ppss))
    (goto-char (nth 1 (syntax-ppss))))))

(defun my/doom-set-mark ()
  (interactive)
  (point-to-register (read-char "Mark register: ")))

(defun my/doom-jump-mark ()
  (interactive)
  (jump-to-register (read-char "Jump to mark: ")))

(defun my/doom-centered-top ()
  (interactive)
  (recenter-top-bottom 0))

(defun my/doom-centered-middle ()
  (interactive)
  (recenter-top-bottom (/ (window-height) 2)))

(defun my/doom-centered-bottom ()
  (interactive)
  (recenter-top-bottom (- (window-height) 2)))

(defun my/doom-set-window-top ()
  (interactive)
  (move-to-window-line 0)
  (recenter 0))

(defun my/doom-set-window-middle ()
  (interactive)
  (move-to-window-line (/ (window-height) 2)))

(defun my/doom-set-window-bottom ()
  (interactive)
  (move-to-window-line -1))

(defun my/doom--whole-bounds (bounds)
  "Return WHOLE-style bounds for a WORD-LIKE BOUNDS pair."
  (when bounds
    (let ((end (cdr bounds)))
      (save-excursion
        (goto-char end)
        (skip-chars-forward " \t")
        (cons (car bounds) (point))))))

(defun my/doom--bounds-kind (kind bounds)
  (pcase kind
    ('inner bounds)
    ('whole (my/doom--whole-bounds bounds))))

(defun my/doom--find-opening-pair (open close)
  (let ((depth 0)
        (pos (point)))
    (when (eq (char-after pos) open)
      (throw 'found pos))
    (setq pos (1- pos))
    (catch 'found
      (while (>= pos (point-min))
        (let ((char (char-after pos)))
          (cond
           ((eq char close)
            (setq depth (1+ depth)))
           ((eq char open)
            (if (zerop depth)
                (throw 'found pos)
              (setq depth (1- depth))))))
        (setq pos (1- pos)))
      nil)))

(defun my/doom--find-closing-pair (open close position)
  (let ((depth 1)
        (pos (1+ position)))
    (catch 'found
      (while (< pos (point-max))
        (let ((char (char-after pos)))
          (cond
           ((eq char open)
            (setq depth (1+ depth)))
           ((eq char close)
            (setq depth (1- depth))
            (when (zerop depth)
              (throw 'found pos)))))
        (setq pos (1+ pos)))
      nil)))

(defun my/doom--bounds-pair (open close kind)
  (let ((opening (my/doom--find-opening-pair open close)))
    (when opening
      (let ((closing (my/doom--find-closing-pair open close opening)))
        (when closing
          (pcase kind
            ('inner (cons (1+ opening) closing))
            ('whole (cons opening (1+ closing)))))))))

(defun my/doom--find-string-start (delimiter)
  (let ((pos (point)))
    (if (eq (char-after pos) delimiter)
        pos
      (when (> pos (point-min))
        (setq pos (1- pos))
        (catch 'found
          (while (>= pos (point-min))
            (let ((char (char-after pos)))
              (when (and (eq char delimiter)
                         (not (eq (char-before pos) ?\\)))
                (throw 'found pos)))
            (setq pos (1- pos)))
          nil)))))

(defun my/doom--find-string-end (delimiter from)
  (save-excursion
    (goto-char (1+ from))
    (catch 'found
      (while (< (point) (point-max))
        (let ((char (char-after (point))))
          (when (and (eq char delimiter)
                     (not (eq (char-before (point)) ?\\)))
            (throw 'found (point))))
        (forward-char))
      nil)))

(defun my/doom--bounds-string (delimiter kind)
  (let ((start (my/doom--find-string-start delimiter)))
    (when start
      (let ((end (my/doom--find-string-end delimiter start)))
        (when end
          (pcase kind
            ('inner (cons (1+ start) end))
            ('whole (cons start (1+ end)))))))))

(defun my/doom--bounds-line (kind)
  (pcase kind
    ('inner (cons (line-beginning-position) (line-end-position)))
    ('whole (cons (line-beginning-position)
                  (save-excursion (forward-line 1) (point))))))

(defun my/doom--text-object (kind object)
  "Return bounds for text OBJECT according to KIND."
  (let ((thing-bounds nil)
        (string-bounds nil))
    (cond
     ((or (eq object ?w) (eq object ?W))
      (setq thing-bounds (bounds-of-thing-at-point 'word))
      (my/doom--bounds-kind kind thing-bounds))
     ((eq object ?s)
      (setq thing-bounds (bounds-of-thing-at-point 'symbol))
      (my/doom--bounds-kind kind thing-bounds))
     ((eq object ?p)
      (bounds-of-thing-at-point 'paragraph))
     ((eq object ?l)
      (my/doom--bounds-line kind))
     ((eq object ?m)
      (bounds-of-thing-at-point 'sentence))
     ((eq object ?\")
      (setq string-bounds (my/doom--bounds-string ?\" kind))
      string-bounds)
     ((eq object ?\')
      (setq string-bounds (my/doom--bounds-string ?\' kind))
      string-bounds)
     ((eq object ?`)
      (setq string-bounds (my/doom--bounds-string ?` kind))
      string-bounds)
     ((or (eq object ?\() (eq object ?\)))
      (my/doom--bounds-pair ?\( ?\) kind))
     ((or (eq object ?\[) (eq object ?\]))
      (my/doom--bounds-pair ?\[ ?\] kind))
     ((or (eq object ?{) (eq object ?}))
      (my/doom--bounds-pair ?{ ?} kind))
     ((or (eq object ?<) (eq object ?>))
      (my/doom--bounds-pair ?< ?> kind))
     (t nil))))

(defun my/doom--apply-bounds (bounds operation)
  "Apply OPERATION to BOUNDS."
  (pcase operation
    ('delete (kill-region (car bounds) (cdr bounds)))
    ('copy (copy-region-as-kill (car bounds) (cdr bounds)))
    ('change
     (kill-region (car bounds) (cdr bounds))
     (evil-insert-state 1))
    ('downcase (downcase-region (car bounds) (cdr bounds)))
    ('upcase (upcase-region (car bounds) (cdr bounds)))
    ('toggle-case (my/doom--map-chars #'my/doom--toggle-char (car bounds) (cdr bounds)))))

(defun my/doom--motion-bounds (motion &optional count)
  "Return bounds formed by current point and a motion with COUNT."
  (let ((count (or count 1)))
    (save-excursion
      (let ((start (point)))
      (pcase motion
        ('forward-word (my/doom-forward-word count))
        ('backward-word (my/doom-backward-word count))
        ('word-end (forward-word count))
        ('forward-WORD (my/doom-forward-WORD count))
        ('backward-WORD (my/doom-backward-WORD count))
        ('WORD-end (dotimes (_ count)
                     (skip-chars-forward "^ \t\n")
                     (skip-chars-forward " \t\n"))
         (skip-syntax-backward "^ ")
         (point))
        ('bol (move-beginning-of-line))
        ('first-nonblank (back-to-indentation))
        ('eol (end-of-line))
        ('bol-buffer (beginning-of-buffer))
        ('eol-buffer (end-of-buffer))
        ('paragraph-backward (backward-paragraph count))
        ('paragraph-forward (forward-paragraph count))
        ('line-current
         (beginning-of-line)
         (setq start (point))
         (forward-line count)))
      (cons (min start (point)) (max start (point)))))))

(defun my/doom-operator (operation)
  "Read one operator sequence and apply OPERATION."
  (interactive)
  (let ((count (prefix-numeric-value current-prefix-arg)))
    (if (use-region-p)
        (my/doom--apply-bounds
         (cons (region-beginning) (region-end)) operation)
      (let* ((seq (read-key-sequence "Operator: "))
             (desc (key-description seq)))
        (cond
         ((string= desc "w")
          (my/doom--apply-bounds (my/doom--motion-bounds 'forward-word count) operation))
         ((string= desc "W")
          (my/doom--apply-bounds (my/doom--motion-bounds 'forward-WORD count) operation))
         ((string= desc "e")
          (my/doom--apply-bounds (my/doom--motion-bounds 'word-end count) operation))
         ((string= desc "E")
          (my/doom--apply-bounds (my/doom--motion-bounds 'WORD-end count) operation))
         ((string= desc "b")
          (my/doom--apply-bounds (my/doom--motion-bounds 'backward-word count) operation))
         ((string= desc "B")
          (my/doom--apply-bounds (my/doom--motion-bounds 'backward-WORD count) operation))
         ((string= desc "0")
          (my/doom--apply-bounds (my/doom--motion-bounds 'bol count) operation))
         ((string= desc "^")
          (my/doom--apply-bounds (my/doom--motion-bounds 'first-nonblank count) operation))
         ((string= desc "$")
          (my/doom--apply-bounds (my/doom--motion-bounds 'eol count) operation))
         ((string= desc "g g")
          (my/doom--apply-bounds (my/doom--motion-bounds 'bol-buffer count) operation))
         ((string= desc "G")
          (my/doom--apply-bounds (my/doom--motion-bounds 'eol-buffer count) operation))
         ((or (and (eq operation 'delete) (string= desc "d"))
              (and (eq operation 'copy) (string= desc "y"))
              (and (eq operation 'change) (string= desc "c")))
          (my/doom--apply-bounds (my/doom--motion-bounds 'line-current count) operation))
         ((string= desc "{")
          (my/doom--apply-bounds (my/doom--motion-bounds 'paragraph-backward count) operation))
         ((string= desc "}")
          (my/doom--apply-bounds (my/doom--motion-bounds 'paragraph-forward count) operation))
       ((string-match "\\`[ia] " desc)
        (let* ((parts (split-string desc " " t))
               (kind (if (string= (car parts) "i") 'inner 'whole))
               (object (aref (cadr parts) 0)))
          (if (memq kind '(inner whole))
              (my/doom--apply-bounds (my/doom--text-object kind object) operation)
            (message "Unknown text object: %s" desc))))
       (t (message "Unsupported operator: %s" desc)))))))

(defun my/doom-operator-delete ()
  (interactive)
  (my/doom-operator 'delete))

(defun my/doom-operator-copy ()
  (interactive)
  (my/doom-operator 'copy))

(defun my/doom-operator-change ()
  (interactive)
  (my/doom-operator 'change))

(defun my/doom-operator-downcase ()
  (interactive)
  (my/doom-operator 'downcase))

(defun my/doom-operator-upcase ()
  (interactive)
  (my/doom-operator 'upcase))

(defun my/doom-operator-toggle-case ()
  (interactive)
  (my/doom-operator 'toggle-case))

(defvar my/doom-last-find nil
  "Last character find: (CHAR TYPE DIRECTION), where DIRECTION is `forward' or `backward'.")

(defun my/doom--find (arg char type direction)
  "Find CHAR according to TYPE and DIRECTION."
  (let ((case-fold-search nil)
        (needle (char-to-string char))
        found)
    (dotimes (_ arg)
      (condition-case nil
          (if (eq direction 'forward)
              (setq found (search-forward needle nil t 1))
            (setq found (search-backward needle nil t 1)))
        (search-failed nil)))
    (when found
      (setq my/doom-last-find (list char type direction))
      (pcase type
        ('find
         (if (eq direction 'forward)
             (goto-char (match-beginning 0))
           (goto-char (match-beginning 0))))
        ('till
         (if (eq direction 'forward)
             (goto-char (match-beginning 0))
           (goto-char (1+ (match-end 0))))))
      (point))))

(defun my/doom-find-forward ()
  (interactive)
  (let ((char (read-char "Find: ")))
    (my/doom--find 1 char 'find 'forward)))

(defun my/doom-find-backward ()
  (interactive)
  (let ((char (read-char "Find backward: ")))
    (my/doom--find 1 char 'find 'backward)))

(defun my/doom-till-forward ()
  (interactive)
  (let ((char (read-char "Till: ")))
    (my/doom--find 1 char 'till 'forward)))

(defun my/doom-till-backward ()
  (interactive)
  (let ((char (read-char "Till backward: ")))
    (my/doom--find 1 char 'till 'backward)))

(defun my/doom-repeat-find ()
  (interactive "p")
  (pcase-let ((`(,char ,type ,direction) my/doom-last-find))
    (when char
      (my/doom--find (or arg 1) char type direction))))

(defun my/doom-repeat-find-reverse ()
  (interactive "p")
  (pcase-let ((`(,char ,type ,direction) my/doom-last-find))
    (when char
      (my/doom--find (or arg 1) char type
                     (if (eq direction 'forward) 'backward 'forward)))))

(defun my/doom-search-symbol-forward ()
  (interactive)
  (let ((symbol (thing-at-point 'symbol t)))
    (when symbol
      (isearch-forward-regexp (regexp-quote symbol)))))

(defun my/doom-search-symbol-backward ()
  (interactive)
  (let ((symbol (thing-at-point 'symbol t)))
    (when symbol
      (isearch-backward-regexp (regexp-quote symbol)))))

(provide 'my-doom)
;;; my-doom.el ends here
