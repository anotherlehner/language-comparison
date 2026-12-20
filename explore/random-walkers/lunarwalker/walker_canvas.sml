val screenWidth = 240
val screenHeight = 136

type walker = { x: int, y: int }

fun step ({x, y}: walker) : walker =
    { x = x + WalkerHelpers.randomOffset (), y = y + WalkerHelpers.randomOffset () }

fun show (ctx: WalkerHelpers.canvasContext, {x, y}: walker) : unit =
    WalkerHelpers.drawPixel (ctx, x, y, "#ff0044")

fun gameLoop (ctx: WalkerHelpers.canvasContext, w: walker) : unit =
    let
        val nextWalker = step w
        val () = show (ctx, nextWalker)
    in
        WalkerHelpers.requestFrame (fn () => gameLoop (ctx, nextWalker))
    end

fun main () =
    let
        val ctx = WalkerHelpers.getContext "tic80-canvas"
        val () = WalkerHelpers.clearCanvas (ctx, screenWidth, screenHeight, "#1a1c2c")
        val () = WalkerHelpers.drawText (ctx, "Random Walker (SML)", 5, 12, "#f4f4f4")
        val initialWalker = { x = screenWidth div 2, y = screenHeight div 2 }
    in
        gameLoop (ctx, initialWalker)
    end

(* Entry Point *)
val () = main ()