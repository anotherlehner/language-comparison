flexCyan = [88, 255, 255]
flexMagenta = [255, 88, 255]

flexColumns = 28
flexRows = 28
flexPoints = []

window.setup = ->
  canvas = createCanvas(640, 640).parent('canvas-container')
  pixelDensity 1
  noFill()

window.draw = ->
  background 3, 7, 12

  # AI made a mistake right here. I don't think it intended this fill to cover
  # all the grid lines because later prompts removed it
  fill 255, 88, 255, 180

  time = millis() / 1000
  forceX = width / 2 + sin(time * 0.62) * width * 0.18
  forceY = height / 2 + cos(time * 0.47) * height * 0.14
  reach = 128

  flexPoints = []
  flexStrains = []
  for row in [0...flexRows]
    flexPoints[row] = []
    flexStrains[row] = []
    y = map row, 0, flexRows - 1, 38, height - 38

    for column in [0...flexColumns]
      x = map column, 0, flexColumns - 1, 38, width - 38
      edgeTension = sin(PI * column / (flexColumns - 1)) *
        sin(PI * row / (flexRows - 1))
      dx = x - forceX
      dy = y - forceY
      falloff = exp -(dx * dx + dy * dy) / (2 * reach * reach)
      strain = falloff * edgeTension
      drift = sin(y * 0.014 + time * 1.2) * 9 * edgeTension
      flexStrains[row][column] = strain

      flexPoints[row][column] = createVector(
        x + dx * strain * 0.58 + drift
        y + dy * strain * 0.46 + sin(x * 0.013 - time) * 7 * edgeTension
      )

  noStroke()
  for row in [0...flexRows]
    beginShape()
    for column in [0...flexColumns]
      flexPoint = flexPoints[row][column]
      vertex flexPoint.x, flexPoint.y
    endShape()

  for column in [0...flexColumns]
    beginShape()
    for row in [0...flexRows]
      flexPoint = flexPoints[row][column]
      vertex flexPoint.x, flexPoint.y
    endShape()

  cyanColor = color flexCyan...
  whiteColor = color 255
  magentaColor = color flexMagenta...
  for row in [0...flexRows]
    for column in [0...flexColumns - 1]
      firstPoint = flexPoints[row][column]
      secondPoint = flexPoints[row][column + 1]
      segmentIntensity = (flexStrains[row][column] + flexStrains[row][column + 1]) / 2
      segmentColor = if segmentIntensity < 0.5
        lerpColor magentaColor, whiteColor, segmentIntensity * 2
      else
        lerpColor whiteColor, cyanColor, (segmentIntensity - 0.5) * 2
      stroke red(segmentColor), green(segmentColor), blue(segmentColor), map(segmentIntensity, 0, 1, 70, 210)
      strokeWeight map segmentIntensity, 0, 1, 0.65, 1.2
      line firstPoint.x, firstPoint.y, secondPoint.x, secondPoint.y

  for column in [0...flexColumns]
    for row in [0...flexRows - 1]
      firstPoint = flexPoints[row][column]
      secondPoint = flexPoints[row + 1][column]
      segmentIntensity = (flexStrains[row][column] + flexStrains[row + 1][column]) / 2
      segmentColor = if segmentIntensity < 0.5
        lerpColor magentaColor, whiteColor, segmentIntensity * 2
      else
        lerpColor whiteColor, cyanColor, (segmentIntensity - 0.5) * 2
      stroke red(segmentColor), green(segmentColor), blue(segmentColor), map(segmentIntensity, 0, 1, 70, 210)
      strokeWeight map segmentIntensity, 0, 1, 0.65, 1.2
      line firstPoint.x, firstPoint.y, secondPoint.x, secondPoint.y

  push()
  noStroke()
  fill 255
  textSize 16
  text 'Flex', 10, height - 10
  pop()

window.keyPressed = ->
  saveCanvas 'flex.png' if key is 's'