(local winning-lines
  [[1 2 3] [4 5 6] [7 8 9]
   [1 4 7] [2 5 8] [3 6 9]
   [1 5 9] [3 5 7]])

(fn new-game []
  {:board ["" "" "" "" "" "" "" "" ""]
   :turn "X"
   :result "playing"})

;; Match the Unicode whitespace recognized by the Dart version's \s.
(local spaces
  [(string.char 194 160)
   (string.char 225 154 128)
   (.. (string.char 226 128) "[" (string.char 128) "-" (string.char 138) "]")
   (string.char 226 128 168)
   (string.char 226 128 169)
   (string.char 226 128 175)
   (string.char 226 129 159)
   (string.char 227 128 128)
   (string.char 239 187 191)])

(fn parse-move [input]
  (var text (string.gsub (string.lower input) "%s" ""))
  (each [_ space (ipairs spaces)]
    (set text (string.gsub text space "")))
  (let [(row col) (string.match text "^([abc]),?([123])$")]
    (if row
        (+ (* (- (string.byte row) (string.byte "a")) 3) (tonumber col))
        (let [(col row) (string.match text "^([123]),?([abc])$")]
          (when row
            (+ (* (- (string.byte row) (string.byte "a")) 3) (tonumber col)))))))

(fn move [game position]
  (if (or (not= game.result "playing")
          (not= (type position) "number")
          (not= (% position 1) 0)
          (< position 1) (> position 9)
          (not= (. game.board position) ""))
      false
      (do
        (tset game.board position game.turn)
        (var won false)
        (each [_ line (ipairs winning-lines)]
          (when (and (= (. game.board (. line 1)) game.turn)
                     (= (. game.board (. line 2)) game.turn)
                     (= (. game.board (. line 3)) game.turn))
            (set won true)))
        (var has-empty false)
        (each [_ cell (ipairs game.board)]
          (when (= cell "") (set has-empty true)))
        (if won
            (set game.result game.turn)
            has-empty
            (set game.turn (if (= game.turn "X") "O" "X"))
            (set game.result "draw"))
        true)))

(fn computer-move [game random]
  (if (or (not= game.result "playing") (not= game.turn "O"))
      false
      (let [available []]
        (each [i cell (ipairs game.board)]
          (when (= cell "") (table.insert available i)))
        (move game (. available (random (length available)))))))

{:new new-game :parse-move parse-move :move move :computer-move computer-move}
