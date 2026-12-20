open Raylib

module PosSet = Set.Make (struct
  type t = int * int
  let compare = compare
end)

let logical_w, logical_h, scale = 240, 136, 4
let screen_w, screen_h = logical_w * scale, logical_h * scale

let bg_color = Color.create 0x1a 0x1c 0x2c 255
let pixel_color = Color.create 0xff 0x00 0x44 255
let text_color = Color.create 0xf4 0xf4 0xf4 255

let record_visit (x, y) visited =
  if x >= 0 && x < logical_w && y >= 0 && y < logical_h then
    PosSet.add (x, y) visited
  else
    visited

let step (x, y) =
  (x + Random.int 3 - 1, y + Random.int 3 - 1)

let draw_grid visited =
  PosSet.iter
    (fun (x, y) -> draw_rectangle (x * scale) (y * scale) scale scale pixel_color)
    visited

let rec main_loop pos visited =
  if not (window_should_close ()) then
    let next_pos = step pos in
    let next_visited = record_visit next_pos visited in
    begin
      begin_drawing ();
      clear_background bg_color;
      draw_grid next_visited;
      draw_text "Random Walker (OCaml Raylib)" 10 10 20 text_color;
      end_drawing ();
      main_loop next_pos next_visited
    end

let () =
  begin
    Random.self_init ();
    init_window screen_w screen_h "Random Walker (OCaml Raylib)";
    set_target_fps 60;
    let start_pos = (logical_w / 2, logical_h / 2) in
    main_loop start_pos (record_visit start_pos PosSet.empty);
    close_window ()
  end