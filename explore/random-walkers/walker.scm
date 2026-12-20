(import scheme
        chicken.base
        chicken.random
        (srfi 69)
        raylib)

(define logical-width 240)
(define logical-height 136)
(define scale 4)
(define screen-width (* logical-width scale))
(define screen-height (* logical-height scale))
(define bg-color (make-color #x1a #x1c #x2c 255))
(define pixel-color (make-color #xff #x00 #x44 255))
(define text-color (make-color #xf4 #xf4 #xf4 255))

(define walker-x (inexact->exact (floor (/ logical-width 2))))
(define walker-y (inexact->exact (floor (/ logical-height 2))))

(define visited-grid (make-hash-table))

(define (record-visit! x y)
  (when (and (>= x 0) (< x logical-width)
             (>= y 0) (< y logical-height))
    (hash-table-set! visited-grid (+ x (* y logical-width)) #t)))

(define (random-offset)
  (- (pseudo-random-integer 3) 1))

(define (step-walker!)
  (set! walker-x (+ walker-x (random-offset)))
  (set! walker-y (+ walker-y (random-offset)))
  (record-visit! walker-x walker-y))

(define (draw-grid)
  (hash-table-for-each
   visited-grid
   (lambda (key val)
     (let ((x (modulo key logical-width))
           (y (quotient key logical-width)))
       (draw-rectangle (* x scale) (* y scale) scale scale pixel-color)))))

(define (main)
  (init-window screen-width screen-height "Random Walker (CHICKEN Scheme)")
  (set-target-fps 60)
  (record-visit! walker-x walker-y)
  (let loop ()
    (unless (window-should-close?)
      (step-walker!)
      (begin-drawing)
        (clear-background bg-color)
        (draw-grid)
        (draw-text "Random Walker (CHICKEN Scheme)" 10 10 20 text-color)
      (end-drawing)
      (loop)))
  (close-window))

(main)
