(ns example.app)

(def base-width 320)
(def base-height 240)
(def scale-factor 4)
(def screen-width (* base-width scale-factor))
(def screen-height (* base-height scale-factor))
(def bg-color "#1a1c2c")
(def pixel-color "#ff0044")
(def text-color "#f4f4f4")

(defonce walker (atom [(/ base-width 2) (/ base-height 2)]))

(defn random-step []
  (dec (rand-int 3))) ; Returns -1, 0, or 1

(defn step-walker [[x y]]
  [(+ x (random-step))
   (+ y (random-step))])

(defn setup []
  (js/createCanvas screen-width screen-height)
  (js/background bg-color)
  (js/fill text-color)
  (js/textFont "monospace")
  (js/textSize (* 8 scale-factor))
  (js/text "Random Walker 2 (ClojureScript + p5.js)" (* 5 scale-factor) (* 12 scale-factor)))

(defn draw []
  (let [[x y] (swap! walker step-walker)]
    (js/push)
    (js/scale scale-factor) ; Scales coordinates and stroke width by 4x
    (js/stroke pixel-color)
    (js/point x y)
    (js/pop)))

(defn ^:export init []
  (set! (.-setup js/window) setup)
  (set! (.-draw js/window) draw))
