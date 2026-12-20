# Sketch state
x = 200
y = 200
vx = 3.2
vy = 2.4
radius = 28
trail = []
maxTrail = 24

# Runs once when the sketch starts
@setup = ->
  createCanvas 600, 400
  colorMode HSB, 360, 100, 100, 100
  noStroke()

# Runs continuously every frame
@draw = ->
  background 230, 25, 14, 100

  # Update position
  x += vx
  y += vy

  # Bounce off canvas edges
  if x - radius < 0 or x + radius > width
    vx = -vx
    x = constrain x, radius, width - radius

  if y - radius < 0 or y + radius > height
    vy = -vy
    y = constrain y, radius, height - radius

  # Record trail points
  trail.push { x, y }
  trail.shift() if trail.length > maxTrail

  # Draw fading trail
  for pt, i in trail
    alpha = map i, 0, trail.length - 1, 5, 65
    size = map i, 0, trail.length - 1, radius * 0.4, radius * 1.6
    fill 195, 80, 95, alpha
    ellipse pt.x, pt.y, size, size

  # Draw main orb (color shifts horizontally)
  hue = map x, 0, width, 160, 320
  fill hue, 85, 100, 100
  ellipse x, y, radius * 2, radius * 2

# Interactive click: nudge velocity toward the pointer
@mousePressed = ->
  if mouseX >= 0 and mouseX <= width and mouseY >= 0 and mouseY <= height
    dx = mouseX - x
    dy = mouseY - y
    mag = hypot dx, dy
    if mag > 0
      speed = 4.5
      vx = (dx / mag) * speed
      vy = (dy / mag) * speed

new p5()
