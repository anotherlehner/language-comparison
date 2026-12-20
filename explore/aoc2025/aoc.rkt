#lang racket

(define (parse-line line)
  (let* ([trimmed (string-trim line)]
         [_ (when (< (string-length trimmed) 2)
              (error "Invalid input line (too short)" trimmed))]
         [dir-str (substring trimmed 0 1)]
         [num-str (substring trimmed 1)]
         [d (hash-ref #hash(("L" . -1) ("R" . 1)) dir-str #f)]
         [n (string->number num-str)])
    (when (or (not d) (not n))
      (error "Invalid input line (bad format)" trimmed))
    (list d n)))

(define (load-input-file path)
  (with-handlers ([exn:fail? 
                   (lambda (e) 
                     (eprintf "An unexpected error occurred: ~a\n" (exn-message e))
                     #f)]) ;; Return #f to represent failure/nil
    (if (file-exists? path)
        (let ([lines (file->lines path)])
          (filter-map (lambda (l)
                        (let ([t (string-trim l)])
                          (if (non-empty-string? t)
                              (parse-line t)
                              #f)))
                      lines))
        (error "File not found"))))

(define (enter-combination turns)
  (define-values (final-scale total-passed-zero)
    (for/fold ([scale 50]
               [passed-zero 0])
              ([turn turns])
      (match-define (list sign num) turn)
      (let* ([new-s (modulo (+ scale (* sign num)) 100)]
             [is-zero? (zero? new-s)])
        (values new-s
                (if is-zero? (add1 passed-zero) passed-zero)))))
  (printf "Scale: ~a, passed zero: ~a times.\n" final-scale total-passed-zero))

(define (main)
  (define turns (load-input-file "input.txt"))
  (cond
    [(and turns (not (empty? turns)))
     (displayln "Starting combination entry...")
     (enter-combination turns)]
    [else
     (displayln "The resulting list is empty.")]))

(main)
