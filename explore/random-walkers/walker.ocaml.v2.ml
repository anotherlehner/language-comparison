open Raylib

(* Low-res logical dimensions *)
let logical_width = 240
let logical_height = 136

(* Scale factor (4x scaling = 960x544 window) *)
let scale = 4
let screen_width = logical_width * scale
let screen_height = logical_height * scale

(* Palette definitions *)
let bg_color = Color.create 0x1a 0x1c 0x2c 255
let pixel_color = Color.create 0xff 0x00 0x44 255
let text_color = Color.create 0xf4 0xf4 0xf4 255

(* Walker state (mutable logical coordinates) *)
let walker_x = ref (logical_width / 2)
let walker_y = ref (logical_height / 2)

(* Grid storage to persist pixels across double-buffered frames
   Hash key: encoded integer (x + y * logical_width) *)
let visited_grid = Hashtbl.create 1024

let record_visit x y =
  if x >= 0 && x < logical_width && y >= 0 && y < logical_height then
    Hashtbl.replace visited_grid (x + (y * logical_width)) true

(* Yields -1, 0, or 1 *)
let random_offset () =
  Random.int 3 - 1

let step_walker () =
  walker_x := !walker_x + random_offset ();
  walker_y := !walker_y + random_offset ();
  record_visit !walker_x !walker_y

let draw_grid () =
  Hashtbl.iter
    (fun key _ ->
      let x = key mod logical_width in
      let y = key / logical_width in
      draw_rectangle (x * scale) (y * scale) scale scale pixel_color)
    visited_grid

let main () =
  Random.self_init ();
  init_window screen_width screen_height "Random Walker (OCaml Raylib)";
  set_target_fps 60;

  (* Mark starting position *)
  record_visit !walker_x !walker_y;

  (* Main loop *)
  while not (window_should_close ()) do
    step_walker ();

    begin_drawing ();
    clear_background bg_color;
    (* Render stored pixels as scaled cells *)
    draw_grid ();
    (* UI Header text *)
    draw_text "Random Walker (OCaml Raylib)" 10 10 20 text_color;
    end_drawing ()
  done;

  close_window ()

let () = main ()

