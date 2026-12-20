import p5

proc setup() {.exportc.} =
  createCanvas(480, 320)
  textSize(24)

proc draw() {.exportc.} =
  background(240)
  fill(30, 120, 220)
  circle(240, 140, 90)
  fill(20)
  text("Hello from Nim + p5.js!", 100, 235)
