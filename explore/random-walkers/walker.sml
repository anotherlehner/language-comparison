type canvasContext = JavaScript.ref

val getContext : string -> canvasContext = _import "getContext"
val clearCanvas : canvasContext * int * int * string -> unit = _import "clearCanvas"
val drawPixel : canvasContext * int * int * string -> unit = _import "drawPixel"
val drawText : canvasContext * string * int * int * string -> unit = _import "drawText"
val randomOffset : unit -> int = _import "randomOffset"
val requestFrame : (unit -> unit) -> unit = _import "requestFrame"

val screenWidth = 240
val screenHeight = 136

type walker = { x: int, y: int }

fun step ({x, y}: walker) : walker =
    { x = x + randomOffset (), y = y + randomOffset () }

fun show (ctx: canvasContext, {x, y}: walker) : unit =
    drawPixel (ctx, x, y, "#ff0044")

fun gameLoop (ctx: canvasContext, w: walker) : unit =
    let
        val nextWalker = step w
        val () = show (ctx, nextWalker)
    in
        requestFrame (fn () => gameLoop (ctx, nextWalker))
    end

fun main () =
    let
        val ctx = getContext "tic80-canvas"
        val () = clearCanvas (ctx, screenWidth, screenHeight, "#1a1c2c")
        val () = drawText (ctx, "Random Walker (SML)", 5, 12, "#f4f4f4")
        val initialWalker = { x = screenWidth div 2, y = screenHeight div 2 }
    in
        gameLoop (ctx, initialWalker)
    end

val () = main ()