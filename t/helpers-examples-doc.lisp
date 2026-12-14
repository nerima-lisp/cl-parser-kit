(in-package :cl-parser-kit/test)

;;; The published pages are Org documents. These helpers read the same Org
;;; syntax orgsite renders, so a page that renders correctly also satisfies
;;; the assertions below.

(defun org-verbatim-block-boundary-p (line)
  "True when LINE opens or closes a block whose body is not inline markup."
  (let ((trimmed (string-downcase (string-left-trim '(#\Space #\Tab) line))))
    (some (lambda (prefix)
            (local-string-prefix-p prefix trimmed))
          '("#+begin_src" "#+end_src"
            "#+begin_example" "#+end_example"
            "#+begin_export" "#+end_export"))))

(defun org-markup-open-boundary-p (line position)
  "True when POSITION can open an Org inline code span on LINE."
  (or (zerop position)
      (let ((previous (char line (1- position))))
        (or (member previous '(#\Space #\Tab))
            (find previous "-('\"{")))))

(defun org-markup-close-boundary-p (line position)
  "True when POSITION can close an Org inline code span on LINE."
  (or (= position (length line))
      (let ((following (char line position)))
        (or (member following '(#\Space #\Tab))
            (find following "-.,:!?;'\")}\\[")))))

(defun org-inline-code-at (line position)
  "Return (VALUES CONTENT END) when an inline code span opens at POSITION."
  (let ((delimiter (char line position)))
    (when (and (member delimiter '(#\= #\~))
               (org-markup-open-boundary-p line position)
               (< (1+ position) (length line))
               (not (find (char line (1+ position)) '(#\Space #\Tab))))
      (loop for end from (1+ position) below (length line)
            when (and (char= (char line end) delimiter)
                      (not (find (char line (1- end)) '(#\Space #\Tab)))
                      (org-markup-close-boundary-p line (1+ end)))
              return (values (subseq line (1+ position) end) (1+ end))))))

(defun org-inline-code-contents (line)
  "Return the contents of every =...= and ~...~ span on LINE."
  (let ((contents '())
        (position 0))
    (loop while (< position (length line))
          do (multiple-value-bind (content end) (org-inline-code-at line position)
               (if content
                   (progn (push content contents)
                          (setf position end))
                   (incf position))))
    (nreverse contents)))

(defun org-code-identifiers (name)
  "Return every inline code identifier in the Org document NAME, downcased."
  (let ((identifiers '())
        (verbatim nil))
    (with-input-from-string (stream (doc-file-contents name))
      (loop for line = (read-line stream nil nil)
            while line
            do (cond
                 ((org-verbatim-block-boundary-p line)
                  (setf verbatim (not verbatim)))
                 (verbatim)
                 (t
                  (dolist (identifier (org-inline-code-contents line))
                    (when (plusp (length identifier))
                      (push (string-downcase identifier) identifiers)))))))
    (nreverse identifiers)))

;;; Links are [[target]] or [[target][description]]. A local target is a
;;; relative path, optionally behind `file:`, optionally followed by a
;;; `::search` suffix that selects a heading or id inside the file.
(defun org-link-target (contents start)
  "Return (VALUES TARGET END) for the Org link whose \"[[\" starts at START."
  (let* ((target-start (+ start 2))
         (target-end (or (position-if (lambda (character)
                                        (member character '(#\] #\[)))
                                      contents
                                      :start target-start)
                         (error "unterminated Org link at offset ~D" start)))
         (close (search "]]" contents :start2 target-end)))
    (unless close
      (error "unterminated Org link at offset ~D" start))
    (values (subseq contents target-start target-end) (+ close 2))))

(defun org-local-link-path (target)
  "Return the on-disk path TARGET names, or NIL when it is not a local link."
  (let* ((path (if (local-string-prefix-p "file:" target)
                   (subseq target (length "file:"))
                   target))
         (search-start (search "::" path))
         (path (if search-start (subseq path 0 search-start) path)))
    (unless (or (zerop (length path))
                (local-string-prefix-p "#" path)
                (local-string-prefix-p "*" path)
                (local-string-prefix-p "mailto:" path)
                (string-contains-p "://" path))
      path)))

(defun org-local-links (name)
  (let ((contents (doc-file-contents name))
        (links '()))
    (loop with position = 0
          for start = (search "[[" contents :start2 position)
          while start
          do (multiple-value-bind (target next) (org-link-target contents start)
               (let ((path (org-local-link-path target)))
                 (when path
                   (push path links)))
               (setf position next))
          finally (return (nreverse links)))))

(defun org-link-pathname (doc-name target)
  (let ((doc-directory (make-pathname :name nil :type nil
                                      :defaults (doc-file-path doc-name))))
    (merge-pathnames target doc-directory)))

(defun assert-document-contains-all (doc-name snippets)
  (assert-string-contains-all (doc-file-contents doc-name) snippets))

(defmacro register-document-snippet-test (name document snippets)
  `(it-sequential ,(string-downcase (string name))
     (assert-document-contains-all ,document ,snippets)))

(defmacro register-document-snippet-tests (&body specs)
  `(progn
     ,@(loop for (name document snippets) in specs
             collect `(register-document-snippet-test ,name ,document ,snippets))))
