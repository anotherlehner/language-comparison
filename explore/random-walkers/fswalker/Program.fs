open Fable.Core
open Fable.Core.JsInterop
open Browser.Dom

// --- p5.js Bindings ---

[<Global>]
let createCanvas (width: float) (height: float) : unit = jsNative

[<Global>]
[<Emit("background($1)")>]
let background (gray: float) : unit = jsNative

[<Global>]
[<Emit("background($1)")>]
let backgroundColor (colorText: string) : unit = jsNative

[<Global>]
let rect (x: float) (y: float) (w: float) (h: float) : unit = jsNative

[<Global>]
let ellipse (x: float) (y: float) (w: float) (h: float) : unit = jsNative

[<Global>]
let fill (colorText: string) : unit = jsNative

[<Global>]
let textFont (fontName: string) : unit = jsNative

[<Global>]
let textSize (size: float) : unit = jsNative

[<Global>]
let text (message: string) (x: float) (y: float) : unit = jsNative

[<Global>]
let push () : unit = jsNative

[<Global>]
let pop () : unit = jsNative

[<Global>]
let scale (factor: float) : unit = jsNative

[<Global>]
let stroke (colorText: string) : unit = jsNative

[<Global>]
let point (x: float) (y: float) : unit = jsNative

// Fix: Bind to p5.js random() expecting a native JS array
[<Global("random")>]
let private p5RandomArray (choices: 'T[]) : 'T = jsNative

// Helper to bridge F# list -> JS array -> p5.js random()
let randomChoice (choices: 'T list) : 'T =
    choices |> List.toArray |> p5RandomArray

// --- App Setup ---

let baseWidth = 160.0
let baseHeight = 120.0
let scaleFactor = 6.0
let screenWidth = baseWidth * scaleFactor
let screenHeight = baseHeight * scaleFactor

let bgColor = "#1a1c2c"
let pixelColor = "#ff0044"
let textColor = "#f4f4f4"

// Keep positions as floats
let mutable walkerX = baseWidth / 2.0
let mutable walkerY = baseHeight / 2.0

let stepWalker () =
    walkerX <- walkerX + randomChoice [-1.0; 0.0; 1.0]
    walkerY <- walkerY + randomChoice [-1.0; 0.0; 1.0]

let private setup () =
    createCanvas screenWidth screenHeight
    backgroundColor bgColor
    fill textColor
    textFont "monospace"
    textSize (scaleFactor * 8.0)
    text "Random Walker (F# + p5.js)" (scaleFactor * 5.0) (scaleFactor * 12.0)

let private draw () =
    stepWalker () // Executed with ()
    push ()       // Executed with ()
    scale scaleFactor
    stroke pixelColor
    point walkerX walkerY
    pop ()        // Executed with ()

window?setup <- setup
window?draw <- draw