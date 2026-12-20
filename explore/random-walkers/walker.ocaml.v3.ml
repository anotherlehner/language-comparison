open Raylib

let logical_w, logical_h, scale = 240, 136, 4
let screen_w, screen_h = logical_w * scale, logical_h * scale

let bg_color = Color.create 0x1a 0x1c 0x2c 255
let pixel_color = Color.create 0xff 0x00 0x44 255
let text_color = Color.create 0xf4 0xf4 0xf4 255

let x, y = ref (logical_w / 2), ref (logical_h / 2)
let grid = Hashtbl.create 1024

let record_visit px py =
  if px >= 0 && px < logical_w && py >= 0 && py < logical_h then
    Hashtbl.replace grid (px + (py * logical_w)) true

let step () =
  begin
    x := !x + Random.int 3 - 1;
    y := !y + Random.int 3 - 1;
    record_visit !x !y
  end

let draw_grid () =
  Hashtbl.iter
    (fun k _ ->
      draw_rectangle ((k mod logical_w) * scale) ((k / logical_w) * scale) scale scale pixel_color)
    grid

let () =
  begin
    Random.self_init ();
    init_window screen_w screen_h "Random Walker (OCaml Raylib)";
    set_target_fps 60;
    record_visit !x !y;
    while not (window_should_close ()) do
      step ();
      begin_drawing ();
      clear_background bg_color;
      draw_grid ();
      draw_text "Random Walker (OCaml Raylib)" 10 10 20 text_color;
      end_drawing ()
    done;
    close_window ()
  end