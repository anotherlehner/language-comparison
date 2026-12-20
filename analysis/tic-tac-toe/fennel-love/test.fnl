(local Game (require "game"))

(fn equal [actual expected]
  (assert (= actual expected) (.. (tostring actual) " ~= " (tostring expected))))

(each [_ input (ipairs ["a 1" "A 1" "a,1" "A,   1" "1 A" "1,a" " a \t 1 "])]
  (equal (Game.parse-move input) 1))
(equal (Game.parse-move "c3") 9)
(equal (Game.parse-move "2b") 5)
(each [_ input (ipairs ["" "a" "1" "d1" "a4" "aa1" "a12" "a,,1" ",a1" "a1," "a-1"])]
  (equal (Game.parse-move input) nil))
(each [_ space (ipairs [(string.char 194 160) (string.char 225 154 128)
                        (string.char 226 128 128) (string.char 226 128 138)
                        (string.char 226 128 168) (string.char 226 128 169)
                        (string.char 226 128 175) (string.char 226 129 159)
                        (string.char 227 128 128) (string.char 239 187 191)])]
  (equal (Game.parse-move (.. "A" space "1")) 1))
(equal (Game.parse-move (.. "a" (string.char 226 128 139) "1")) nil)

(local lines [[1 2 3] [4 5 6] [7 8 9]
              [1 4 7] [2 5 8] [3 6 9]
              [1 5 9] [3 5 7]])
(each [_ line (ipairs lines)]
  (let [game (Game.new)
        others []]
    (for [i 1 9]
      (when (and (not= i (. line 1)) (not= i (. line 2)) (not= i (. line 3)))
        (table.insert others i)))
    (each [_ position (ipairs [(. line 1) (. others 1) (. line 2)
                                (. others 2) (. line 3)])]
      (assert (Game.move game position)))
    (equal game.result "X")
    (assert (not (Game.move game (. others 3))))))

(let [game (Game.new)]
  (each [_ position (ipairs [1 4 2 5 9 6])]
    (assert (Game.move game position)))
  (equal game.result "O"))

(let [game (Game.new)]
  (each [_ position (ipairs [1 2 3 5 4 6 8 7 9])]
    (assert (Game.move game position)))
  (equal game.result "draw")
  (assert (not (Game.computer-move game math.random))))

(let [game (Game.new)]
  (assert (not (Game.move game 0)))
  (assert (not (Game.move game 10)))
  (assert (not (Game.move game 1.5)))
  (assert (not (Game.computer-move game math.random)))
  (equal game.turn "X")
  (assert (Game.move game 1))
  (assert (not (Game.move game 1)))
  (equal game.turn "O")
  (assert (Game.computer-move game (fn [n] (equal n 8) 1)))
  (equal (. game.board 1) "X")
  (equal (. game.board 2) "O")
  (equal game.turn "X"))

;; Exercise the LÖVE callbacks without opening a window.
(tset package.preload :utf8
  (fn []
    {:offset (fn [text index]
               (assert (= index -1))
               (var i (length text))
               (while (and (> i 0) (= (math.floor (/ (string.byte text i) 64)) 2))
                 (set i (- i 1)))
               (if (> i 0) i nil))}))
(var drawn [])
(var quit-called false)
(tset _G :love
  {:graphics {:newFont (fn [...] {}) :setColor (fn [...] nil)
              :setFont (fn [...] nil)
              :printf (fn [value ...] (table.insert drawn value))
              :clear (fn [...] nil) :rectangle (fn [...] nil)
              :setScissor (fn [...] nil)}
   :keyboard {:setTextInput (fn [...] nil) :setKeyRepeat (fn [...] nil)}
   :math {:random (fn [...] 1)}
   :event {:quit (fn [] (set quit-called true))}})
(require "main")
(love.load)

(fn shows? [value]
  (set drawn [])
  (love.draw)
  (var found false)
  (each [_ item (ipairs drawn)]
    (when (= item value) (set found true)))
  found)

(love.textinput "invalid")
(love.keypressed "return")
(assert (shows? "Invalid move. Try a coordinate such as a,1."))
(love.keypressed "f2")
(love.textinput (.. "A,1" (string.char 194 160) "x"))
(love.keypressed "backspace")
(love.keypressed "backspace")
(love.keypressed "return")
(assert (and (shows? "X") (shows? "O")))
(love.keypressed "f2")
(love.mousepressed 81 185 1)
(love.textinput "a1")
(love.keypressed "return")
(assert (shows? "That cell is occupied. Try again."))
(love.keypressed "f2")
(love.textinput "A,   1")
(love.keypressed "return")
(love.textinput "c3")
(love.keypressed "return")
(love.mousepressed 81 305 1)
(love.mousepressed 321 305 1)
(assert (shows? "Computer wins!"))
(love.mousepressed 400 50 1)
(assert (shows? "Your turn"))
(love.keypressed "escape")
(assert quit-called)
(print "All tests passed.")
