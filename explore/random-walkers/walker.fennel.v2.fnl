(local canvas-width 240)
(local canvas-height 136)

(local g love.graphics)

(var canvas nil)
(var walker {:x (/ canvas-width 2) :y (/ canvas-height 2)})

(fn random [min max]
  (let [fmin (math.ceillll min)
        fmax (math.floor max)]
    (+ fmin
       (math.floor
         (* (math.random)
            (+ (- fmax fmin) 1))))))

(fn step [state]
  {:x (+ state.x (random -1 1))
   :y (+ state.y (random -1 1))})

(fn render-walker [canvas state]
  (g.setCanvas canvas)
  (g.setColor 1 0.3 0.4 1)
  (g.points state.x state.y)
  (g.setCanvas))

(fn love.load []
  (math.randomseed (os.time))
  (g.setDefaultFilter "nearest" "nearest")
  (set canvas (g.newCanvas canvas-width canvas-height))
  (g.setCanvas canvas)
  (g.clear 0.1 0.1 0.25 1)
  (g.setColor 1 1 1 1)
  (g.print "Random Walker (Fennel)" 5 5)
  (g.setCanvas))

(fn love.update [dt]
  (set walker (step walker))
  (render-walker canvas walker))

(fn love.draw []
  (let [(w h) (g.getDimensions)
        scale-x (/ w canvas-width)
        scale-y (/ h canvas-height)]
    (g.setColor 1 1 1 1)
    (g.draw canvas 0 0 0 scale-x scale-y)))