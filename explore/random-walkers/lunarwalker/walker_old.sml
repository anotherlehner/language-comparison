(* Types & Foreign Interop Declarations for LunarML *)
type canvasContext = JavaScript.value ref

fun getContext (id: string) : canvasContext =
    JavaScript.call (JavaScript.global "getContext", #[JavaScript.fromString id])

fun clearCanvas (ctx: canvasContext, w: int, h: int, color: string) : unit =
    ignore (JavaScript.call (JavaScript.global "clearCanvas", #[
        ctx,
        JavaScript.fromInt w,
        JavaScript.fromInt h,
        JavaScript.fromString color
    ]))

fun drawPixel (ctx: canvasContext, x: int, y: int, color: string) : unit =
    ignore (JavaScript.call (JavaScript.global "drawPixel", #[
        ctx,
        JavaScript.fromInt x,
        JavaScript.fromInt y,
        JavaScript.fromString color
    ]))

fun drawText (ctx: canvasContext, text: string, x: int, y: int, color: string) : unit =
    ignore (JavaScript.call (JavaScript.global "drawText", #[
        ctx,
        JavaScript.fromString text,
        JavaScript.fromInt x,
        JavaScript.fromInt y,
        JavaScript.fromString color
    ]))

fun randomOffset () : int =
    JavaScript.toInt (JavaScript.call (JavaScript.global "randomOffset", #[]))

fun requestFrame (cb: unit -> unit) : unit =
    let
        val jsCb = JavaScript.callback (fn _ => (cb (); JavaScript.undefined))
    in
        ignore (JavaScript.call (JavaScript.global "requestAnimationFrame", #[jsCb]))
    end

(* Game Constants *)
val screenWidth = 240
val screenHeight = 136

(* State Record *)
type walker = { x: int, y: int }

fun step ({x, y}: walker) : walker =
    { x = x + randomOffset (), y = y + randomOffset () }

fun show (ctx: canvasContext, {x, y}: walker) : unit =
    (* TIC-80 Color 8 (Bright Red) *)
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
        (* BOOT: Clear background (TIC-80 Color 13) & print title *)
        val () = clearCanvas (ctx, screenWidth, screenHeight, "#1a1c2c")
        val () = drawText (ctx, "Random Walker (SML)", 5, 12, "#f4f4f4")

        val initialWalker = { x = screenWidth div 2, y = screenHeight div 2 }
    in
        gameLoop (ctx, initialWalker)
    end

(* Entry Point *)
val () = main ()