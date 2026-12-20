#lang racket

(define (list-current-directory)
  (define current-dir (current-directory))
  (displayln "------------------------------------------------")
  (printf "Contents of: ~a\n" current-dir)
  (displayln "------------------------------------------------")
  (for ([item (directory-list)])
    (if (directory-exists? item)
        (printf "[DIR]  ~a\n" item)
        (printf "[FILE] ~a\n" item))))

(list-current-directory)