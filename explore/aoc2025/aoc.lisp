(ql:quickload :serapeum) ; Requires Quicklisp to load the library

(defun parse-line (line)
  (let* ((line (string-trim '(#\Space #\Newline #\Tab #\Return) line))
         (dir-char (char line 0))
         (num-str (subseq line 1))
         (d (case dir-char (#\L -1) (#\R 1) (t (error "Invalid code: ~A" dir-char)))))
    (values d (parse-integer num-str))))

(defun load-file (path)
  (handler-case
      (~>> (read-file-lines path :if-does-not-exist nil) ; serapeum:read-file-lines
           (mapcar #'string-trim '(#\Space #\Newline #\Tab #\Return))
           (remove-if #'emptyp)
           (mapcar (lambda (l) (multiple-value-list (parse-line l)))))
    (error (e)
      (format *error-output* "Error: ~A~%" e) nil)))

(defun enter-combination (turns)
  (loop with scale = 50
        with passed-zero = 0
        for (sign num) in turns
        do (setf scale (mod (+ scale (* sign num)) 100))
           (when (< scale 0) (incf scale 100))
           (when (zerop scale) (incf passed-zero))
        finally (format t "Scale: ~A, passed zero: ~A times.~%" scale passed-zero)))

(defun main ()
  (let ((turns (load-file "input.txt")))
    (if turns
        (progn
          (format t "Starting combination entry...~%")
          (enter-combination turns))
        (format t "The resulting list is empty.~%"))))

(main)