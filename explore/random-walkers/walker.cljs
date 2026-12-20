(ns walker.core)

(def screen-width 240)
(def screen-height 136)
(def bg-color "#1a1c2c")
(def pixel-color "#ff0044")
(def text-color "#f4f4f4")

(defonce walker (atom [(/ screen-width 2) (/ screen-height 2)]))

(defn random-step []
  (dec (rand-int 3))) ; Returns -1, 0, or 1

(defn step-walker [[x y]]
  [(+ x (random-step))
   (+ y (random-step))])

(defn draw-rect! [ctx x y color & [w h]]
  (set! (.-fillStyle ctx) color)
  (.fillRect ctx x y (or w 1) (or h 1)))

(defn boot! [ctx]
  (draw-rect! ctx 0 0 bg-color screen-width screen-height)
  (set! (.-fillStyle ctx) text-color)
  (set! (.-font ctx) "8px monospace")
  (.fillText ctx "Random Walker (ClojureScript)" 5 12))

(defn tick! [ctx]
  (let [[x y] (swap! walker step-walker)]
    (draw-rect! ctx x y pixel-color)
    (.requestAnimationFrame js/window #(tick! ctx))))

(defn ^:export init []
  (when-let [canvas (.getElementById js/document "tic80-canvas")]
    (let [ctx (.getContext canvas "2d")]
      (boot! ctx)
      (tick! ctx))))