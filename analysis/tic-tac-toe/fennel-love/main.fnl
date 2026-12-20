(local utf8 (require "utf8"))
(local Game (require "game"))

(var game nil)
(var input "")
(var message "")
(var fonts nil)
(local board-x 80)
(local board-y 184)
(local cell-size 120)
(local restart-x 382)
(local restart-y 40)
(local restart-w 100)
(local restart-h 34)

(local colors
  {:background [0.045 0.065 0.105]
   :panel [0.075 0.105 0.16]
   :cell [0.105 0.145 0.21]
   :text [0.92 0.95 0.98]
   :muted [0.57 0.64 0.73]
   :x [0.38 0.82 0.79]
   :o [1 0.61 0.45]
   :error [1 0.64 0.57]})

(fn restart []
  (set game (Game.new))
  (set input "")
  (set message ""))

(fn love.load []
  (set fonts {:title (love.graphics.newFont 29)
              :body (love.graphics.newFont 16)
              :small (love.graphics.newFont 13)
              :mark (love.graphics.newFont 70)})
  (love.keyboard.setTextInput true)
  (love.keyboard.setKeyRepeat true)
  (restart))

(fn make-move [position]
  (when (= game.result "playing")
    (if (not (Game.move game position))
        (set message "That cell is occupied. Try again.")
        (do
          (set input "")
          (set message "")
          (when (= game.result "playing")
            (assert (Game.computer-move game love.math.random)
                    "Computer could not make a move"))))))

(fn love.textinput [text]
  (when (= game.result "playing") (set input (.. input text))))

(fn love.keypressed [key]
  (if (= key "escape")
      (love.event.quit)
      (= key "f2")
      (restart)
      (and (= game.result "playing") (= key "backspace"))
      (let [offset (utf8.offset input -1)]
        (when offset (set input (string.sub input 1 (- offset 1)))))
      (and (= game.result "playing") (or (= key "return") (= key "kpenter")))
      (let [position (Game.parse-move input)]
        (if position
            (make-move position)
            (set message "Invalid move. Try a coordinate such as a,1.")))))

(fn love.mousepressed [x y button]
  (when (= button 1)
    (if (and (>= x restart-x) (< x (+ restart-x restart-w))
             (>= y restart-y) (< y (+ restart-y restart-h)))
        (restart)
        (and (>= x board-x) (< x (+ board-x (* cell-size 3)))
             (>= y board-y) (< y (+ board-y (* cell-size 3))))
        (let [column (math.floor (/ (- x board-x) cell-size))
              row (math.floor (/ (- y board-y) cell-size))]
          (make-move (+ (* row 3) column 1))))))

(fn draw-text [color font value x y width ?align]
  (love.graphics.setColor color)
  (love.graphics.setFont font)
  (love.graphics.printf value x y width (or ?align "left")))

(fn love.draw []
  (let [g love.graphics]
    (g.clear colors.background)
    (g.setColor colors.panel)
    (g.rectangle "fill" 24 24 472 702 16 16)

    (draw-text colors.text fonts.title "Tic-tac-toe" 42 37 300)
    (draw-text colors.muted fonts.small "YOU  X     /     COMPUTER  O" 44 80 300)
    (g.setColor colors.cell)
    (g.rectangle "fill" restart-x restart-y restart-w restart-h 8 8)
    (draw-text colors.text fonts.small "Restart  F2" restart-x (+ restart-y 9) restart-w "center")

    (let [statuses {:playing "Your turn" :X "You win!"
                    :O "Computer wins!" :draw "It is a draw!"}]
      (draw-text colors.text fonts.body (. statuses game.result) 80 119 360 "center"))

    (for [i 0 2]
      (draw-text colors.muted fonts.body (tostring (+ i 1))
                 (+ board-x (* i cell-size)) 155 cell-size "center")
      (draw-text colors.muted fonts.body (string.char (+ (string.byte "a") i))
                 42 (+ board-y (* i cell-size) 49) 26 "center"))

    (each [i mark (ipairs game.board)]
      (let [x (+ board-x (* (% (- i 1) 3) cell-size))
            y (+ board-y (* (math.floor (/ (- i 1) 3)) cell-size))]
        (g.setColor colors.cell)
        (g.rectangle "fill" (+ x 3) (+ y 3) (- cell-size 6) (- cell-size 6) 10 10)
        (when (not= mark "")
          (draw-text (. colors (string.lower mark)) fonts.mark mark x (+ y 15) cell-size "center"))))

    (draw-text colors.muted fonts.small "TYPE A COORDINATE AND PRESS ENTER" 80 566 360)
    (g.setColor colors.cell)
    (g.rectangle "fill" 80 590 360 48 8 8)
    (g.setScissor 94 590 332 48)
    (draw-text colors.text fonts.body (.. input (if (= game.result "playing") "|" "")) 96 604 328)
    (g.setScissor)
    (draw-text colors.error fonts.small message 80 651 360)
    (draw-text colors.muted fonts.small
               (if (= game.result "playing") "Click a cell or type a,1" "Press F2 to play again")
               80 687 360 "center")))
