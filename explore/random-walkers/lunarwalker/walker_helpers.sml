(* Types & Foreign Interop Declarations for LunarML *)
structure WalkerHelpers = 
struct
    type canvasContext = JavaScript.value

    val console = JavaScript.global "console"
    val document = JavaScript.global "document"
    val window = JavaScript.global "window"

    fun getContext (id: WideChar.string) : canvasContext =
        JavaScript.method (window, "getContext") #[JavaScript.fromWideString id]

    fun clearCanvas (ctx: canvasContext, w: int, h: int, color: WideChar.string) : unit =
        ignore (JavaScript.method (window, "clearCanvas") #[
            ctx,
            JavaScript.fromInt w,
            JavaScript.fromInt h,
            JavaScript.fromWideString color
        ])

    fun drawPixel (ctx: canvasContext, x: int, y: int, color: WideChar.string) : unit =
        ignore (JavaScript.method (window, "drawPixel") #[
            ctx,
            JavaScript.fromInt x,
            JavaScript.fromInt y,
            JavaScript.fromWideString color
        ])

    fun drawText (ctx: canvasContext, text: WideChar.string, x: int, y: int, color: WideChar.string) : unit =
        ignore (JavaScript.method (window, "drawText") #[
            ctx,
            JavaScript.fromWideString text,
            JavaScript.fromInt x,
            JavaScript.fromInt y,
            JavaScript.fromWideString color
        ])

    fun randomOffset () : int =
        JavaScript.unsafeFromValue (JavaScript.method (window, "randomOffset") #[])

    fun requestFrame (cb: unit -> unit) : unit =
        let
            val jsCb = JavaScript.callback (fn _ => (cb ()))
        in
            ignore (JavaScript.method (window, "requestFrame") #[jsCb])
        end
end