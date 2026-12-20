// 1. Define window object representation for @set
type window
@val external window: window = "window"

// 2. Lifecycle @set bindings (2 arguments: target object + value)
@set external setSetup: (window, unit => unit) => unit = "setup"
@set external setDraw: (window, unit => unit) => unit = "draw"

// 3. Global p5.js FFI bindings
@val external createCanvas: (float, float) => unit = "createCanvas"
@val external background: float => unit = "background"
@val external fill: string => unit = "fill"
@val external stroke: string => unit = "stroke"
@val external rect: (float, float, float, float) => unit = "rect"
@new external initP5Global: unit => unit = "p5"

// Walker state
type walker = {
  mutable x: float,
  mutable y: float,
}

let step = (w: walker) => {
  let dx = Math.random() *. 4.0 -. 2.0
  let dy = Math.random() *. 4.0 -. 2.0
  w.x = w.x +. dx
  w.y = w.y +. dy
}

let renderWalker = (w: walker) => {
  fill("#fff")
  stroke("#fff")
  rect(w.x, w.y, 2.0, 2.0)
}

let main = () => {
  let w = {x: 200.0, y: 200.0}

  window->setSetup(() => {
    createCanvas(400.0, 400.0)
    background(0.0)
  })

  window->setDraw(() => {
    renderWalker(w)
    step(w)
  })

  initP5Global()
}

main()