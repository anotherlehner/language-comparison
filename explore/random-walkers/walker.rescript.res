type canvas
type context2d

@val @scope("document")
external getElementById: string => Nullable.t<canvas> = "getElementById"

@send external getContext2d: (canvas, @as("2d") _) => context2d = "getContext"
@send external fillRect: (context2d, float, float, float, float) => unit = "fillRect"
@set external setFillStyle: (context2d, string) => unit = "fillStyle"
@val external requestAnimationFrame: (unit => unit) => int = "requestAnimationFrame"

type walker = {
  mutable x: float,
  mutable y: float,
}

let step = (w: walker) => {
  let dx = Js.Math.random() *. 4.0 -. 2.0
  let dy = Js.Math.random() *. 4.0 -. 2.0
  w.x = w.x +. dx
  w.y = w.y +. dy
}

let draw = (ctx: context2d, w: walker) => {
  ctx->setFillStyle("#333333")
  ctx->fillRect(w.x, w.y, 2.0, 2.0)
}

let main = () => {
  switch getElementById("canvas")->Nullable.toOption {
  | Some(canvas) => {
      let ctx = canvas->getContext2d
      let w = {x: 200.0, y: 200.0}
      let rec loop = () => {
        draw(ctx, w)
        step(w)
        let _ = requestAnimationFrame(loop)
      }
      loop()
    }
  | None => ()
  }
}

main()
