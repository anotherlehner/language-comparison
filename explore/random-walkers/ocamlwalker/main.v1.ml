open Js_of_ocaml

(* --- Helper to log directly to browser console --- *)
let log (msg : string) : unit =
  Js.Unsafe.fun_call (Js.Unsafe.js_expr "console.log") [| Js.Unsafe.inject (Js.string msg) |] |> ignore

(* --- FFI Bindings --- *)
let create_canvas (p : Js.Unsafe.any) (w : int) (h : int) : unit =
  ignore (Js.Unsafe.meth_call p "createCanvas" [| Js.Unsafe.inject w; Js.Unsafe.inject h |])

let background (p : Js.Unsafe.any) (gray : int) : unit =
  ignore (Js.Unsafe.meth_call p "background" [| Js.Unsafe.inject gray |])

let stroke (p : Js.Unsafe.any) (gray : int) : unit =
  ignore (Js.Unsafe.meth_call p "stroke" [| Js.Unsafe.inject gray |])

let stroke_weight (p : Js.Unsafe.any) (weight : int) : unit =
  ignore (Js.Unsafe.meth_call p "strokeWeight" [| Js.Unsafe.inject weight |])

let point (p : Js.Unsafe.any) (x : float) (y : float) : unit =
  ignore (Js.Unsafe.meth_call p "point" [| Js.Unsafe.inject x; Js.Unsafe.inject y |])

let random_int (p : Js.Unsafe.any) (min : int) (max : int) : int =
  let r : float = Js.Unsafe.meth_call p "random" [| Js.Unsafe.inject min; Js.Unsafe.inject max |] in
  int_of_float (floor r)

(* --- Walker Class --- *)
class walker (p : Js.Unsafe.any) width height = object
  val mutable x : float = float_of_int width /. 2.0
  val mutable y : float = float_of_int height /. 2.0

  method show =
    stroke p 0;          (* Black color *)
    stroke_weight p 4;   (* 4px thick points so it stands out clearly *)
    point p x y

  method step =
    let choice = random_int p 0 4 in
    match choice with
    | 0 -> x <- x +. 2.0  (* Move 2px per step for faster visual feedback *)
    | 1 -> x <- x -. 2.0
    | 2 -> y <- y +. 2.0
    | _ -> y <- y -. 2.0
end

(* --- Sketch Setup Routine --- *)
let init_sketch (p : Js.Unsafe.any) : unit =
  log "[OCaml] Sketch binding initialized with p5 instance.";
  let w = ref None in

  Js.Unsafe.set p "setup" (Js.wrap_callback (fun () ->
    log "[OCaml] p5 setup() running...";
    create_canvas p 640 240;
    background p 220; (* Light gray background *)
    w := Some (new walker p 640 240);
    log "[OCaml] Canvas created and Walker initialized."
  ));

  Js.Unsafe.set p "draw" (Js.wrap_callback (fun () ->
    match !w with
    | Some walker ->
        walker#step;
        walker#show
    | None -> ()
  ))

(* --- Main Entry Point --- *)
let start () =
  log "[OCaml] Instantiating p5 instance via JS bridge...";
  let bridge_fn = Js.Unsafe.pure_js_expr "function(ocamlInit) { new p5(function(p) { ocamlInit(p); }); }" in
  ignore (Js.Unsafe.fun_call bridge_fn [| Js.Unsafe.inject (Js.wrap_callback init_sketch) |]);
  log "[OCaml] Bridge executed successfully."

let () =
  log "[OCaml] Script loaded into browser context.";
  let doc = Dom_html.document in
  let ready_state : Js.js_string Js.t = Js.Unsafe.get doc "readyState" in
  if Js.to_string ready_state = "complete" then
    start ()
  else
    Dom_html.window##.onload := Dom_html.handler (fun _ ->
      start ();
      Js._true
    )

