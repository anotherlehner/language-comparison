(defun list-directory-contents (&optional (dir (uiop:getcwd)))
  (handler-case
      (let ((items (uiop:directory-contents dir)))
        (format t "--- Contents of (~A) ---~%" dir)
        (if items
            (dolist (item items)
              (format t "~A~%" (file-namestring item)))
            (format t "The current directory is empty.~%")))
    (file-error ()
      (format t "Error: Directory (~A) does not exist or cannot be accessed.~%" dir))))

(list-directory-contents)