(* A simple text adventure game implemented in OCaml.
 * The game uses a Map to define the room structure and a mutable reference
 * to track the player's current location.
 *)
open Minttea
open Leaves

(* --- 1. Data Types and World Definition --- *)

(* Define the possible directions for movement and exits *)
type model = {
  choices : (string * [ `selected | `unselected ]) list;
  cursor : int;
  cmdstring : string;
  text_input : Text_input.t
}
type direction = North | South | East | West

(* Convert a string command (user input) into a direction type *)
let direction_of_string s =
  match String.lowercase_ascii s with
  | "north" -> Some North
  | "south" -> Some South
  | "east" -> Some East
  | "west" -> Some West
  | _ -> None

(* Convert a direction type into a descriptive string *)
let string_of_direction = function
  | North -> "north"
  | South -> "south"
  | East  -> "east"
  | West  -> "west"

(* A record type defining a single room *)
type room = {
  name: string;
  description: string;
  (* Exits is a list of (Direction, Target Room ID) tuples *)
  exits: (direction * string) list;
}

(* Create a module for the Map data structure keyed by strings (room IDs) *)
module RoomMap = Map.Make(String)

(* Define the entire game world (the map of rooms) *)
let world =
  let add_room id room map = RoomMap.add id room map in
  RoomMap.empty
  (* The Grand Hallway *)
  |> add_room "hall" {
    name = "Grand Hallway";
    description = "You stand in a dusty, echoing hallway. Doors lead off in three directions.";
    exits = [(North, "kitchen"); (West, "study"); (East, "garden")];
  }
  (* The Kitchen *)
  |> add_room "kitchen" {
    name = "The Kitchen";
    description = "The air smells faintly of old spices. A single, dark exit leads back south.";
    exits = [(South, "hall")];
  }
  (* The Study *)
  |> add_room "study" {
    name = "The Study";
    description = "Piles of forgotten books line the walls. A small, unlit fireplace sits opposite the door to the east.";
    exits = [(East, "hall")];
  }
  (* The Garden *)
  |> add_room "garden" {
    name = "The Overgrown Garden";
    description = "The air is damp and cool. Ancient rose bushes choke the paths. You can only go west.";
    exits = [(West, "hall"); (North, "shed")];
  }
  (* The Shed - a dead end *)
  |> add_room "shed" {
    name = "The Garden Shed";
    description = "A rickety wooden shed. It's full of old tools and spiders. There's no way out but south.";
    exits = [(South, "garden")];
  }

(* --- 2. Game State and Utility Functions --- *)

(* The current location of the player. We use a mutable reference for simplicity. *)
let current_room_id = ref "hall"

(* Get the room object for the current location *)
let get_current_room () =
  try
    RoomMap.find !current_room_id world
  with Not_found ->
    { name = "Nowhere"; description = "An error occurred in loading the room."; exits = [] }

(* Print the current room's details *)
let print_room (room : room) =
  Printf.printf "\n--- %s ---\n" room.name;
  Printf.printf "%s\n" room.description;
  match room.exits with
  | [] -> Printf.printf "There are no visible exits.\n"
  | exits_list ->
    let exit_strs = List.map (fun (dir, _) -> string_of_direction dir) exits_list in
    let exit_msg = String.concat ", " exit_strs in
    Printf.printf "Exits: %s\n" exit_msg

(* Attempt to move the player in the given direction *)
let try_move direction =
  let current_room = get_current_room () in
  try
    (* Find the target room ID corresponding to the direction *)
    let target_id = List.assoc direction current_room.exits in
    (* Update the mutable reference *)
    current_room_id := target_id;
    Printf.printf "You go %s.\n" (string_of_direction direction)
  with Not_found ->
    Printf.printf "You cannot go that way from here.\n"

(* --- 3. Command Processing and Game Loop --- *)

let process_command command =
  let parts = String.split_on_char ' ' (String.trim (String.lowercase_ascii command)) in
  match parts with
  | ["quit"] | ["q"] ->
    Printf.printf "\nFarewell! Thanks for playing.\n";
    exit 0 (* Exit the program *)
  | ["look"] | ["l"] ->
    print_room (get_current_room ())
  | ["go"; dir_str] -> (
    match direction_of_string dir_str with
    | Some dir -> try_move dir
    | None -> Printf.printf "I don't understand the direction '%s'.\n" dir_str
  )
  | ["go"] ->
    Printf.printf "Go where? (e.g., go north)\n"
  | ["help"] ->
    Printf.printf "Commands: look (l), go [north|south|east|west], quit (q)\n"
  | _ ->
    Printf.printf "I don't understand that command. Try 'help'.\n"

(* The main recursive game loop *)
let rec game_loop () =
  (* Describe the room first if the player just moved *)
  let current_room = get_current_room () in
  print_room current_room;

  (* Start the input processing loop *)
  let rec input_loop () =
    Printf.printf "\n> ";
    flush stdout; (* Ensure prompt is visible before reading input *)
    let command =
      try
        read_line ()
      with End_of_file ->
        "quit" (* Handle Ctrl+D or end of input stream *)
    in
    process_command command;
    if !current_room_id = current_room.name then (* If location hasn't changed, continue reading commands in the same room *)
      input_loop ()
    else
      () (* Location changed, exit input_loop to trigger print_room in game_loop *)
  in
  input_loop ();
  game_loop () (* Loop back to the start of the game_loop to describe the new room *)

(* --- 4. Initialization and Startup --- *)

(* let () =
  Printf.printf "Welcome to the Simple OCaml Text Adventure!\n";
  Printf.printf "Type 'help' for a list of commands.\n";
  (* Start the game loop *)
  try
    game_loop ()
  with e ->
    (* Catch any unexpected exceptions and exit cleanly *)
    Printf.printf "\nAn unexpected error occurred: %s\n" (Printexc.to_string e);
    exit 1 *)

let initial_model =
  {
    cursor = 0;
    choices =
      [
        ("Buy empanadas 🥟", `unselected);
        ("Buy carrots 🥕", `unselected);
        ("Buy cupcakes 🧁", `unselected);
      ];
    cmdstring = "put command here";
    text_input = Text_input.make "" ();
  }

let init _model = Command.Noop

let update event model =
  match event with
  | Event.KeyDown (Key "q" | Escape) -> (model, Command.Quit)
  | Event.KeyDown (Up | Key "k") ->
      let cursor =
        if model.cursor = 0 then List.length model.choices - 1
        else model.cursor - 1
      in
      ({ model with cursor }, Command.Noop)
  | Event.KeyDown (Down | Key "j") ->
      let cursor =
        if model.cursor = List.length model.choices - 1 then 0
        else model.cursor + 1
      in
      ({ model with cursor }, Command.Noop)
  | Event.KeyDown (Enter | Space) ->
      let toggle status =
        match status with `selected -> `unselected | `unselected -> `selected
      in
      let choices =
        List.mapi
          (fun idx (name, status) ->
            let status = if idx = model.cursor then toggle status else status in
            (name, status))
          model.choices
      in
      ({ model with choices }, Command.Noop)
  | _ -> (model, Command.Noop)

let view model =
  let options =
    model.choices
    |> List.mapi (fun idx (name, checked) ->
           let cursor = if model.cursor = idx then ">" else " " in
           let checked = if checked = `selected then "x" else " " in
           Format.sprintf "%s [%s] %s" cursor checked name)
    |> String.concat "\n"
  in
  Format.sprintf
    {|
What should we buy at the market?

%s

Press q to quit.

  |} options

let app = Minttea.app ~init ~update ~view ()
let () = Minttea.start app ~initial_model

