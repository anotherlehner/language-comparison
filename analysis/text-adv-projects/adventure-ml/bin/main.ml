(* OCaml TUI Adventure Game using Minttea (based on The Elm Architecture) *)

open Mint
open Ansi

(* --- 1. Game Data Structures --- *)

(* The Minttea library (Mint) is assumed to be available. *)

(* Represents a game location. Exits and items are mutable Hashtbls 
   to allow in-game modifications (like taking items or unlocking doors). *)
type location = {
  name : string;
  description : string;
  exits : (string, string) Hashtbl.t; (* direction -> target_room_key *)
  items : (string, bool) Hashtbl.t;  (* item_name -> is_present *)
}

(* Hardcoded World Map Data *)
let create_world () =
  let world = Hashtbl.create 5 in

  let starting_chamber_items = Hashtbl.create 1 in
  Hashtbl.add starting_chamber_items "sword" true;
  let starting_chamber = {
    name = "Starting Chamber";
    description = "You are in a damp, circular chamber. A single torch flickers on the wall. A passage leads north.";
    exits = Hashtbl.of_seq (List.to_seq [("north", "dark_hallway")]);
    items = starting_chamber_items;
  } in
  Hashtbl.add world "starting_chamber" starting_chamber;

  let dark_hallway_items = Hashtbl.create 1 in
  Hashtbl.add dark_hallway_items "key" true;
  let dark_hallway = {
    name = "Dark Hallway";
    description = "The hallway is narrow and unsettlingly dark. The air is cold. There is a locked iron door to the east, and you can return south.";
    exits = Hashtbl.of_seq (List.to_seq [("south", "starting_chamber"); ("east", "treasure_room_locked")]);
    items = dark_hallway_items;
  } in
  Hashtbl.add world "dark_hallway" dark_hallway;

  let treasure_room_unlocked = {
    name = "Treasure Room";
    description = "Piles of gold and jewels glitter under the light. You have found the treasure! You can only exit west.";
    exits = Hashtbl.of_seq (List.to_seq [("west", "dark_hallway")]);
    items = Hashtbl.create 0;
  } in
  Hashtbl.add world "treasure_room_unlocked" treasure_room_unlocked;

  world

(* --- 2. Model (The state of the application) --- *)

(* We don't use Mint's standard text input or viewport types directly in the model 
   but manage the state necessary for custom drawing and internal logic. *)
type model = {
  log_content : string list;
  current_location : string;
  inventory : (string, bool) Hashtbl.t;
  world : (string, location) Hashtbl.t;
  input_value : string;
  width : int;
  height : int;
  is_paused : bool;          (* True if clock is stopped (auto or manual) *)
  is_manually_paused : bool; (* True if user used 'pause' command *)
  should_quit : bool;
}

(* --- 3. Messages (Events that can happen) --- *)

type msg =
  | Key of Mint.key
  | WindowSize of int * int
  | Tick
  | InputUpdate of string

(* --- 4. Commands (Actions to perform) --- *)

(* Command to send a Tick message every second *)
let tick_cmd = Mint.Cmd.tick 1.0 (fun () -> Tick)

(* --- 5. Application Functions --- *)

(* Helper to get location description *)
let get_location_description model =
  match Hashtbl.find_opt model.world model.current_location with
  | None -> "ERROR: Unknown location key."
  | Some loc ->
    let open Printf in
    let header = Style.make [Bold; Foreground (`Custom 220)] in (* E9C46A - Gold *)
    let exit_style = Style.make [Foreground (`Custom 34)] in (* 2A9D8F - Teal *)
    let item_style = Style.make [Foreground (`Custom 202)] in (* E76F51 - Red-Orange *)

    let exits_list = loc.exits
      |> Hashtbl.to_seq
      |> Seq.map (fun (dir, _) -> dir)
      |> List.of_seq
      |> String.concat ", "
    in
    let items_list = loc.items
      |> Hashtbl.to_seq
      |> Seq.filter (fun (_, present) -> present)
      |> Seq.map (fun (item, _) -> item)
      |> List.of_seq
      |> String.concat ", "
    in

    let exits_line = exit_style (sprintf "Exits: %s" exits_list) in
    let items_line = 
      if items_list = "" 
      then ""
      else item_style (sprintf "\nItems you see: %s" items_list)
    in

    header loc.name ^ "\n---\n" ^ loc.description ^ "\n\n" ^ exits_line ^ items_line

(* Helper to append messages to the log *)
let append_to_log model message =
  let log_content = message :: "" :: model.log_content in
  { model with log_content = List.filter (fun s -> s <> "") (List.rev log_content) }
  (* Note: We reverse and then filter to correctly manage empty lines and ordering. *)

(* --- Game Command Handlers --- *)

let handle_go_command model args =
  let open Printf in
  match args with
  | [] -> append_to_log model "Go where? Specify a direction (e.g., north, south, east, west)."
  | direction :: _ ->
    match Hashtbl.find_opt model.world model.current_location with
    | None -> append_to_log model "ERROR: Invalid current location."
    | Some loc ->
      match Hashtbl.find_opt loc.exits direction with
      | None -> 
        append_to_log model (sprintf "You cannot go %s from here." direction)
      | Some target_key when target_key = "treasure_room_locked" ->
        append_to_log model "The iron-bound door is locked."
      | Some target_key ->
        let new_model = { model with current_location = target_key } in
        append_to_log new_model (get_location_description new_model)

let handle_look_command model _args =
  append_to_log model (get_location_description model)

let handle_take_command model args =
  let open Printf in
  let item = String.concat " " args in
  if item = "" then
    append_to_log model "Take what? Specify an item."
  else
    match Hashtbl.find_opt model.world model.current_location with
    | None -> append_to_log model "ERROR: Invalid current location."
    | Some loc ->
      match Hashtbl.find_opt loc.items item with
      | Some true ->
        Hashtbl.remove loc.items item;
        Hashtbl.add model.inventory item true;
        append_to_log model (sprintf "You take the **%s** and place it in your bag." item)
      | _ ->
        append_to_log model (sprintf "I don't see any **%s** here." item)

let handle_inventory_command model =
  if Hashtbl.length model.inventory = 0 then
    append_to_log model "Your inventory is empty."
  else
    let items = model.inventory
      |> Hashtbl.to_seq
      |> Seq.map fst
      |> List.of_seq
      |> String.concat ", "
    in
    append_to_log model ("--- Your Inventory ---\n" ^ items)

let handle_use_command model args =
  let open Printf in
  match args with
  | [] -> append_to_log model "Use what? Specify an item and optionally a target."
  | item :: target_parts ->
    if not (Hashtbl.mem model.inventory item) then
      append_to_log model (sprintf "You don't have a **%s** to use." item)
    else
      let target = 
        match target_parts with
        | "on" :: rest -> String.concat " " rest
        | _ -> ""
      in
      
      (* Specific unlock logic *)
      if item = "key" && model.current_location = "dark_hallway" && target = "keyhole" then
        match Hashtbl.find_opt model.world "dark_hallway" with
        | Some loc when Hashtbl.find_opt loc.exits "east" = Some "treasure_room_locked" ->
          Hashtbl.replace loc.exits "east" "treasure_room_unlocked";
          append_to_log model "The key slides perfectly into the keyhole. With a heavy *CLUNK*, the door unlocks, revealing a path to the east."
        | _ ->
          append_to_log model (sprintf "You try to use the **%s**, but nothing happens here." item)
      else
        append_to_log model (sprintf "You try to use the **%s**, but nothing happens." item)

(* Main Command Processor *)
let process_command model input =
  let input = String.trim (String.lowercase_ascii input) in
  if input = "" then model, Cmd.No_cmd
  else
    let parts = String.split_on_char ' ' input |> List.filter (fun s -> s <> "") in
    let new_model = append_to_log model ("> " ^ input) in
    
    match parts with
    | [] -> new_model, Cmd.No_cmd
    | command :: args ->
      match command with
      | "go" | "walk" | "move" -> handle_go_command new_model args, Cmd.No_cmd
      | "look" | "l" -> handle_look_command new_model args, Cmd.No_cmd
      | "take" | "get" -> handle_take_command new_model args, Cmd.No_cmd
      | "inventory" | "i" -> handle_inventory_command new_model, Cmd.No_cmd
      | "pause" ->
        if not new_model.is_manually_paused then
          { new_model with is_paused = true; is_manually_paused = true }
          |> append_to_log "Game clock manually paused.", Cmd.No_cmd
        else
          append_to_log new_model "Game clock is already manually paused.", Cmd.No_cmd
      | "resume" ->
        if new_model.is_paused && new_model.is_manually_paused then
          let m = { new_model with is_manually_paused = false } in
          let m' = append_to_log m "Game clock manually resumed." in
          if m'.input_value = "" then
            { m' with is_paused = false }, tick_cmd
          else
            m', Cmd.No_cmd
        else if not new_model.is_manually_paused && not new_model.is_paused then
          append_to_log new_model "Game clock is already running.", Cmd.No_cmd
        else (* auto-paused and running command *)
          append_to_log new_model "Game clock is already running (it was automatically paused while typing).", Cmd.No_cmd
      | "quit" | "exit" ->
        append_to_log new_model "Exiting game. Goodbye!", Cmd.Quit
      | _ ->
        append_to_log new_model "Unknown command. Try 'go [direction]', 'look', 'take [item]', 'inventory', 'pause', or 'resume'.", Cmd.No_cmd

(* --- Auto-Pause Logic --- *)

let check_input_pause model =
  if model.is_manually_paused then Cmd.No_cmd
  else
    let input_empty = model.input_value = "" in
    
    if not input_empty && not model.is_paused then
      (* Input present and running -> Auto Pause *)
      { model with is_paused = true }, Cmd.No_cmd
    else if input_empty && model.is_paused then
      (* Input cleared and paused -> Auto Resume *)
      { model with is_paused = false }, tick_cmd
    else
      model, Cmd.No_cmd

(* --- Minttea App Implementation --- *)

(* Initial state *)
let initial_model = 
  let world = create_world () in
  let m = {
    log_content = [];
    current_location = "starting_chamber";
    inventory = Hashtbl.create 5;
    world;
    input_value = "";
    width = 0;
    height = 0;
    is_paused = false;
    is_manually_paused = false;
    should_quit = false;
  } in
  append_to_log m "Welcome to the OCaml TUI Adventure Game!\n\n"
  |> fun m -> append_to_log m (get_location_description m)

let init model =
  (* Start the clock ticking *)
  model, tick_cmd

let update model = function
  | Key key ->
    let input_value = model.input_value in
    let new_input_value, command =
      match key with
      | Enter -> 
        (* Process command, then clear input *)
        let new_model, cmd = process_command model input_value in
        new_model, cmd
      | Backspace -> 
        let new_input = if input_value = "" then "" else String.sub input_value 0 (String.length input_value - 1) in
        { model with input_value = new_input }, Cmd.No_cmd
      | Char c -> 
        { model with input_value = input_value ^ (String.make 1 c) }, Cmd.No_cmd
      | Escape -> 
        { model with should_quit = true }, Cmd.Quit
      | Up | Down | PgUp | PgDown -> 
        (* These keys are usually for scrolling in a viewport, but Minttea handles them implicitly 
           in the final rendering if the content is long enough. We just ignore them here. *)
        model, Cmd.No_cmd
      | _ -> 
        model, Cmd.No_cmd
    in

    (* Check for auto-pause/resume state change after any input event *)
    let model', auto_cmd = check_input_pause new_input_value in
    
    (* If the user pressed Enter, process the command first, then check auto-pause *)
    if key = Enter then
      let final_model, user_cmd = process_command model model.input_value in
      let final_model = { final_model with input_value = "" } in
      let model_after_clear, auto_cmd' = check_input_pause final_model in
      model_after_clear, Cmd.Batch [user_cmd; auto_cmd']
    else
      model', auto_cmd

  | WindowSize (w, h) ->
    { model with width = w; height = h }, Cmd.No_cmd

  | Tick ->
    if model.should_quit then 
      model, Cmd.Quit 
    else if model.is_paused then 
      model, Cmd.No_cmd
    else
      let time_str = 
        Unix.time () 
        |> Unix.localtime 
        |> fun tm -> Printf.sprintf "%02d:%02d:%02d" tm.tm_hour tm.tm_min tm.tm_sec
      in
      let time_msg = 
        Style.make [Foreground (`Custom 208)] time_str (* F4A261 - Orange *)
      in
      append_to_log model ("Current Time: " ^ time_msg), tick_cmd
      
  | InputUpdate new_value ->
    let model' = { model with input_value = new_value } in
    let final_model, auto_cmd = check_input_pause model' in
    final_model, auto_cmd

(* Catch-all for other messages *)
| _ -> model, Cmd.No_cmd

let view model =
  let open Printf in
  let open Mint.Style in

  (* Fixed height for the input container: 1 line prompt + 2 padding + 1 border = 4 lines total *)
  let input_container_height = 4 in 

  (* Calculate remaining height for log/viewport *)
  let log_height = max 1 (model.height - input_container_height) in
  let log_content_height = max 1 (log_height - 2) in (* 2 for logStyle top/bottom padding *)
  
  (* --- 1. Render Log Content --- *)
  let log_view =
    let all_content = String.concat "\n" model.log_content in
    let content_lines = String.split_on_char '\n' all_content in
    
    (* Simple scroll implementation: always show the bottom lines *)
    let visible_content = 
      let len = List.length content_lines in
      if len <= log_content_height then
        all_content
      else
        content_lines
        |> List.rev
        |> fun lst -> List.take log_content_height lst
        |> List.rev
        |> String.concat "\n"
    in

    let log_style = 
      make []
      |> set_width model.width
      |> set_height log_height
      |> set_padding_v 1
      |> set_padding_h 2
      |> set_border Border.thin
      |> set_border_color (Ansi.Custom 94) (* 5D4037 - Brown *)
      |> set_border_side ~top:false ~bottom:false ~left:true ~right:false
    in
    
    log_style visible_content

  (* --- 2. Render Input Content --- *)
  in
  let input_style = 
    make []
    |> set_width model.width
    |> set_height (input_container_height - 1)
    |> set_padding_v 1
    |> set_padding_h 2
    |> set_border Border.thin
    |> set_border_color (Ansi.Custom 35) (* 2A9D8F - Teal *)
    |> set_border_side ~top:true ~bottom:false ~left:false ~right:false
  in

  let input_prompt = Style.make [Bold] (sprintf "> %s" model.input_value) in
  let input_view = input_style input_prompt in
  
  (* --- 3. Join Panes Vertically --- *)
  log_view ^ "\n" ^ input_view

let app : model app =
  { initial_model
  ; init
  ; update
  ; view
  ; subscriptions = (fun _ -> Cmd.No_cmd) (* No fixed subscriptions needed outside of Init *)
  }

let () = Mint.start app

