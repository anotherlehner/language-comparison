; p5.js utility functions
(define (p5/createCanvas p width height)
  (js-invoke p "createCanvas" width height))

(define (p5/backgroundGray p gray)
  (js-invoke p "background" gray))

(define (p5/circle p x y d)
  (js-invoke p "circle" x y d))

(define (p5/random p maximum)
  (js-invoke p "random" maximum))

(define (p5/randomChoices p choices)
  (js-invoke p "random" choices))

(define (p5/floor p number)
  (js-invoke p "floor" number))

(define (p5/fill p color)
  (js-invoke p "fill" color))

(define (p5/textFont p font-name)
  (js-invoke p "textFont" font-name))

(define (p5/textSize p font-size)
  (js-invoke p "textSize" font-size))

(define (p5/text p text x y)
  (js-invoke p "text" text x y))

(define (p5/push p) (js-invoke p "push"))
(define (p5/pop p) (js-invoke p "pop"))
(define (p5/scale p factor) (js-invoke p "scale" factor))
(define (p5/stroke p color) (js-invoke p "stroke" color))
(define (p5/strokeWeight p weight) (js-invoke p "strokeWeight" weight))
(define (p5/point p x y) (js-invoke p "point" x y))
