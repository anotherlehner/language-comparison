type canvas_context

external get_context : string -> canvas_context = "getContext"
external clear_canvas : canvas_context -> int -> int -> string -> unit = "clearCanvas"
external draw_pixel : canvas_context -> int -> int -> string -> unit = "drawPixel"
external draw_text : canvas_context -> string -> int -> int -> string -> unit = "drawText"
external random_offset : unit -> int = "randomOffset"
external request_frame : (unit -> unit) -> unit = "requestFrame"

let screen_width = 240
let screen_height = 136

type walker = { x : int; y : int; }

let step walker =
  { x = walker.x + random_offset ();
    y = walker.y + random_offset () }

let show ctx walker =
  draw_pixel ctx walker.x walker.y "#ff0044"

let rec game_loop ctx walker =
  let next_walker = step walker in
  begin
    show ctx next_walker;
    request_frame (fun () -> game_loop ctx next_walker)
  end

let main () =
  let ctx = get_context "tic80-canvas" in
  let initial_walker = { x = screen_width / 2; y = screen_height / 2 } in
  begin
    clear_canvas ctx screen_width screen_height "#1a1c2c";
    draw_text ctx "Random Walker (OCaml)" 5 12 "#f4f4f4";
    game_loop ctx initial_walker
  end

let () = main ()