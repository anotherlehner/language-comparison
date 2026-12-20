open Js_of_ocaml

let log = print_endline

(* --- 1. Type-Safe p5 Interface --- *)

class type p5 = object
  method createCanvas : int -> int -> unit Js.meth
  method background : int -> unit Js.meth
  method stroke : int -> unit Js.meth
  method strokeWeight : int -> unit Js.meth
  method point : float -> float -> unit Js.meth
  method random : float -> float -> float Js.meth
  method setup : (unit -> unit) Js.callback Js.writeonly_prop
  method draw : (unit -> unit) Js.callback Js.writeonly_prop
end

(* Type representation for the global JavaScript constructor: new p5(sketch) *)
type p5_constructor = ((p5 Js.t -> unit) Js.callback -> p5 Js.t) Js.constr

let p5_ctor : p5_constructor = Js.Unsafe.pure_js_expr "p5"

(* --- 2. Chapter 0 Walker Class --- *)

class walker (p : p5 Js.t) width height = object
  val mutable x : float = float_of_int width /. 2.0
  val mutable y : float = float_of_int height /. 2.0

  method show =
    p##stroke 0;
    p##strokeWeight 4;
    p##point x y

  method step =
    let choice = int_of_float (floor (p##random 0.0 4.0)) in
    match choice with
    | 0 -> x <- x +. 2.0
    | 1 -> x <- x -. 2.0
    | 2 -> y <- y +. 2.0
    | _ -> y <- y -. 2.0
end

(* --- 3. Sketch Definition --- *)

let sketch (p : p5 Js.t) : unit =
  let walker_ref = ref None in

  p##.setup := Js.wrap_callback (fun () ->
    log "[OCaml] Setting up canvas and walker...";
    ignore (p##createCanvas 640 240);
    p##background 220;
    walker_ref := Some (new walker p 640 240)
  );

  p##.draw := Js.wrap_callback (fun () ->
    match !walker_ref with
    | Some w ->
        w#step;
        w#show
    | None -> ()
  )

(* --- 4. Main Entry Point --- *)

let start () =
  log "[OCaml] Initializing p5 instance...";
  ignore (new%js p5_ctor (Js.wrap_callback sketch))

let () =
  Dom_html.window##.onload := Dom_html.handler (fun _ ->
    start ();
    Js._true
  )

