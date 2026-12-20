module App

open Browser.Dom
open Browser.Types
open System

type Walker = { X: int; Y: int }

let screenWidth = 240
let screenHeight = 136
let rng = Random()

let getContext (id: string) : CanvasRenderingContext2D =
    let canvas = document.getElementById(id) :?> HTMLCanvasElement
    canvas.getContext_2d()

let clearCanvas (ctx: CanvasContext2D) (width: int) (height: int) (color: string) =
    ctx.fillStyle <- color
    ctx.fillRect(0.0, 0.0, float width, float height)

let drawPixel (ctx: CanvasContext2D) (x: int) (y: int) (color: string) =
    ctx.fillStyle <- color
    ctx.fillRect(float x, float y, 1.0, 1.0)

let drawText (ctx: CanvasContext2D) (text: string) (x: int) (y: int) (color: string) =
    ctx.fillStyle <- color
    ctx.font <- "10px monospace"
    ctx.fillText(text, float x, float y)

let randomOffset () =
    rng.Next(-1, 2) // Generates -1, 0, or 1

let step (walker: Walker) =
    { X = walker.X + randomOffset ()
      Y = walker.Y + randomOffset () }

let show (ctx: CanvasContext2D) (walker: Walker) =
    drawPixel ctx walker.X walker.Y "#ff0044"

let rec gameLoop (ctx: CanvasContext2D) (walker: Walker) =
    let nextWalker = step walker
    show ctx nextWalker
    window.requestAnimationFrame(fun _ -> gameLoop ctx nextWalker) |> ignore

let main () =
    let ctx = getContext "tic80-canvas"
    clearCanvas ctx screenWidth screenHeight "#1a1c2c"
    drawText ctx "Random Walker (F# / Fable)" 5 12 "#f4f4f4"
    let initialWalker = { X = screenWidth / 2; Y = screenHeight / 2 }
    gameLoop ctx initialWalker

main ()