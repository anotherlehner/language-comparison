WIDTH = 600
HEIGHT = 400

SQSIZE = 8

class Walker
  constructor: (@x, @y) ->

  step: ->
    if random() < 0.5 then @x += random [-SQSIZE, SQSIZE]
    if random() < 0.5 then @y += random [-SQSIZE, SQSIZE]
    if @x < 0 or @x > WIDTH then @x = random WIDTH
    if @y < 0 or @y > HEIGHT then @y = random HEIGHT

  show: ->
    square @x, @y, SQSIZE

w = null

@setup = ->
  createCanvas WIDTH, HEIGHT
  stroke 0
  fill 255
  w = new Walker random(600), random(400)

@draw = ->
  background 128
  w.step()
  w.show()
