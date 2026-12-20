(* Bindings via LunarML's JavaScript module *)
val createCanvas : int * int -> unit = _import "createCanvas"
val background : string -> unit = _import "background"
val stroke : string -> unit = _import "stroke"
val point : int * int -> unit = _import "point"
val fill : string -> unit = _import "fill"
val text : string * int * int -> unit = _import "text"
val random : real * real -> real = _import "random"

val screenWidth = 240
val screenHeight = 136

(* Define walker with mutable coordinate fields *)
type walker = { x: int ref, y: int ref }

(* Global walker instance *)
val w : walker = { x = ref (screenWidth div 2), y = ref (screenHeight div 2) }

(* Helper to generate random offset between -1 and 1 *)
fun randomOffset () =
    Real.round (random (~1.0, 2.0))

(* Mutate the walker's coordinates directly in-place *)
fun step ({x, y}: walker) =
    ( x := !x + randomOffset ();
      y := !y + randomOffset () )

(* Draw using the dereferenced values *)
fun show ({x, y}: walker) =
    ( stroke "#ff0044";
      point (!x, !y) )

fun setup () =
    ( createCanvas (screenWidth, screenHeight);
      background "#1a1c2c";
      fill "#f4f4f4";
      text ("Random Walker (SML)", 5, 12) )

fun draw () =
    ( step w;
      show w )

(* Export functions to JavaScript global scope for p5.js *)
val () =
    ( JavaScript.export ("setup", setup);
      JavaScript.export ("draw", draw) )

