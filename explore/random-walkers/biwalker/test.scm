(load "./p5.scm")

(define base-width 160)
(define base-height 120)
(define scale-factor 8)
(define screen-width (* base-width scale-factor))
(define screen-height (* base-height scale-factor))
(define bg-color "#1a1c2c")
(define pixel-color "#ff0044")
(define text-color "#f4f4f4")
(define walker-x (/ base-width 2))
(define walker-y (/ base-height 2))
(define randomDirections (list -1 0 1))

(define (setup p)
  (p5/createCanvas p screen-width screen-height)
  (p5/backgroundGray p bg-color)
  (p5/fill p text-color)
  (p5/textFont p "monospace")
  (p5/textSize p (* 8 scale-factor))
  (p5/text p "Random Walker (Biwa + p5.js)" (* 5 scale-factor) (* 12 scale-factor)))

(define (randomDirection p)
  (p5/randomChoices p (list->js-array randomDirections)))

(define (step-walker p)
  (set! walker-x (+ walker-x (randomDirection p)))
  (set! walker-y (+ walker-y (randomDirection p))))

(define (draw p)
  (step-walker p)
  (p5/push p)
  (p5/scale p scale-factor)
  (p5/stroke p pixel-color)
  (p5/point p walker-x walker-y)
  (p5/pop p))

(js-new "p5"
  (js-closure
    (lambda (p)
      (js-set! p "setup" (js-closure (lambda () (setup p))))
      (js-set! p "draw" (js-closure (lambda () (draw p)))))))
