(defun parse-line (raw)
  (let ((line (string-trim '(#\Space #\Tab #\Return #\Newline) raw)))
    (when (< (length line) 2) (error "Input line too short: ~a" line))
    (let* ((code (char line 0))
           (num (parse-integer (subseq line 1)))
           (sign (case code (#\L -1) (#\R 1)
                       (otherwise (error "Invalid direction code '~a'. Expected 'L' or 'R'." code)))))
      (list sign num))))

(defun enter-combination (turns)
  (loop with scale = 50 and zeros = 0
        for (sign num) in turns
        do (setf scale (mod (+ scale (* sign num)) 100))
           (when (zerop scale) (incf zeros))
        finally (format t "Scale: ~d, passed zero: ~d times.~%" scale zeros)))

(handler-case
    (with-open-file (in "input2.txt")
      (let ((turns (loop for l = (read-line in nil) while l
                         when (plusp (length (string-trim '(#\Space #\Tab #\Return #\Newline) l)))
                         collect (parse-line l))))
        (if (null turns)
            (format t "The resulting list is empty.~%")
            (progn (format t "Starting combination entry...~%") (enter-combination turns)))))
  (error (e) (format *error-output* "~a~%" e)))