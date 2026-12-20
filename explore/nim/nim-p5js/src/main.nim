import p5

const
  WIDTH = 480.0
  HEIGHT = 320.0
  SQSIZE = 8.0

type Walker = object
  x, y: cfloat

proc step(w: var Walker) =
  if random() < 0.5: w.x += random(-SQSIZE, SQSIZE)
  if random() < 0.5: w.y += random(-SQSIZE, SQSIZE)
  if w.x < 0 or w.x > WIDTH: w.x = random(WIDTH)
  if w.y < 0 or w.y > HEIGHT: w.y = random(HEIGHT)

proc show(w: var Walker) =
  square w.x, w.y, SQSIZE

var w: Walker

proc setup() {.exportc.} =
  createCanvas cint(WIDTH), cint(HEIGHT)
  stroke 0
  fill 255
  w = Walker(x: random(WIDTH), y: random(HEIGHT))

proc draw() {.exportc.} =
  background 128
  w.step()
  w.show()
