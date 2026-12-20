(local canvas-width 240)
(local canvas-height 136)

(local walker
  {:x (/ canvas-width 2)
   :y (/ canvas-height 2)})

(var canvas nil)

(fn random [min max]
  (let [fmin (math.ceil min)
        fmax (math.floor max)]
    (+ fmin
       (math.floor
         (* (math.random)
            (+ (- fmax fmin) 1))))))

(fn walker-step []
  (set walker.x (+ walker.x (random -1 1)))
  (set walker.y (+ walker.y (random -1 1))))

(fn walker-show []
  ;; Draw directly onto the offscreen canvas to preserve the trail
  (love.graphics.setCanvas canvas)
  (love.graphics.setColor 1 0.3 0.4 1) ; Red/pink shade (equivalent to TIC-80 color 8)
  (love.graphics.points walker.x walker.y)
  (love.graphics.setCanvas))

(fn love.load []
  ;; Initialize random seed
  (math.randomseed (os.time))
  
  ;; Set low-resolution filter mode for pixel art rendering
  (love.graphics.setDefaultFilter "nearest" "nearest")
  
  ;; Create canvas and initialize background color (TIC-80 color 13 shade)
  (set canvas (love.graphics.newCanvas canvas-width canvas-height))
  (love.graphics.setCanvas canvas)
  (love.graphics.clear 0.1 0.1 0.25 1)
  (love.graphics.setColor 1 1 1 1)
  (love.graphics.print "Random Walker (Fennel)" 5 5)
  (love.graphics.setCanvas))

(fn love.update [dt]
  (walker-step)
  (walker-show))

(fn love.draw []
  ;; Scale up the 240x136 canvas to fill the window while preserving pixel scale
  (let [(w h) (love.graphics.getDimensions)
        scale-x (/ w canvas-width)
        scale-y (/ h canvas-height)]
    (love.graphics.setColor 1 1 1 1)
    (love.graphics.draw canvas 0 0 0 scale-x scale-y)))

