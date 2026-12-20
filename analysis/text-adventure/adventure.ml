#use "topfind"
#require "yojson"

module J = Yojson.Basic.Util

type room = {
  description : string;
  mutable exits : (string * string) list;
  mutable items : string list;
}

type game = {
  rooms : (string, room) Hashtbl.t;
  messages : (string * string) list;
  treasure : string;
  mutable current : string;
  mutable inventory : string list;
  mutable active : bool;
}

let ( let* ) = Option.bind
let field j k = J.member k j
let str j = J.to_string j
let str_list j = J.to_list j |> List.map str
let assoc_str j = J.to_assoc j |> List.map (fun (k, v) -> (k, str v))

let replace_placeholder tpl val_ =
  match String.index_opt tpl '{' with
  | Some i when i + 1 < String.length tpl && tpl.[i + 1] = '}' ->
      String.sub tpl 0 i ^ val_ ^ String.sub tpl (i + 2) (String.length tpl - i - 2)
  | _ -> tpl

let words s =
  String.split_on_char ' ' s
  |> List.concat_map (String.split_on_char '\t')
  |> List.map String.trim
  |> List.filter (( <> ) "")

let title_case s =
  words (String.lowercase_ascii s)
  |> List.map String.capitalize_ascii
  |> String.concat " "

let set_exit exits dir dest =
  (dir, dest) :: List.remove_assoc dir exits

let rec remove_first x = function
  | [] -> []
  | y :: ys -> if x = y then ys else y :: remove_first x ys

let load_game path =
  let d = Yojson.Basic.from_file path in
  let rooms = Hashtbl.create 8 in
  J.to_assoc (field d "rooms")
  |> List.iter (fun (name, v) ->
      Hashtbl.add rooms name
        {
          description = str (field v "description");
          exits = assoc_str (field v "exits");
          items = str_list (field v "items");
        });
  {
    rooms;
    messages = assoc_str (field d "messages");
    treasure = str (field d "treasure_room");
    current = str (field d "start");
    inventory = [];
    active = true;
  }

let msg g k = List.assoc k g.messages
let say g k v = print_endline (replace_placeholder (msg g k) v)
let say_list g k xs = if xs <> [] then say g k (String.concat ", " xs)
let here g = Hashtbl.find g.rooms g.current
let has g item = List.mem item g.inventory

let show_status g =
  let r = here g in
  let bar = String.make 50 '-' in
  print_endline bar;
  say g "location" g.current;
  print_endline r.description;
  say_list g "exits" (List.map fst r.exits);
  say_list g "items" r.items;
  print_endline bar

let enter g dest =
  g.current <- dest;
  if g.current = g.treasure then (
    say g "game_over" "";
    say g "win" "";
    g.active <- false)

let move g dir =
  let dir = String.lowercase_ascii dir in
  let r = here g in
  match (g.current, dir) with
  | "Entrance Hall", "east" ->
      if has g "Old Key" then (
        say g "door_opens" "";
        r.exits <- set_exit r.exits "east" "Storage Room";
        g.current <- "Storage Room")
      else say g "door_sealed" ""
  | "Storage Room", _
    when has g "Machete" && has g "Old Key" && not (List.mem_assoc "Treasure Chamber" r.exits) ->
      say g "chest_opens" "";
      r.exits <- set_exit r.exits "east" "Treasure Chamber";
      if dir = "east" then enter g "Treasure Chamber" else say g "path_open" ""
  | _ -> (
      match List.assoc_opt dir r.exits with
      | Some dest -> enter g dest
      | None -> say g "cannot_go" dir)

let transfer g taking item =
  let r = here g in
  let from_room, to_room = if taking then (r.items, g.inventory) else (g.inventory, r.items) in
  let ok_msg, miss_msg = if taking then ("picked_up", "no_item") else ("dropped", "not_carrying") in
  if List.mem item from_room then (
    let next_from = remove_first item from_room and next_to = to_room @ [ item ] in
    if taking then (r.items <- next_from; g.inventory <- next_to)
    else (g.inventory <- next_from; r.items <- next_to);
    say g ok_msg item)
  else say g miss_msg item

let item_cmd g taking = function
  | [] -> say g (if taking then "get_what" else "drop_what") ""
  | xs -> transfer g taking (title_case (String.concat " " xs))

let process g cmd =
  match words (String.lowercase_ascii cmd) with
  | [] -> ()
  | ("quit" | "exit") :: _ -> g.active <- false; say g "quit" ""
  | "go" :: dir :: _ -> move g dir
  | [ "go" ] -> say g "go_where" ""
  | ("get" | "take") :: xs -> item_cmd g true xs
  | "drop" :: xs -> item_cmd g false xs
  | "look" :: _ -> show_status g
  | ("inventory" | "i") :: _ ->
      if g.inventory = [] then say g "inventory_empty" "" else say_list g "inventory" g.inventory
  | "help" :: _ -> say g "help" ""
  | _ -> say g "unknown" cmd

let game_loop g =
  say g "welcome" "";
  say g "goal" "";
  while g.active && g.current <> g.treasure do
    show_status g;
    print_string (msg g "prompt");
    flush stdout;
    match read_line () with
    | line -> process g (String.trim line)
    | exception End_of_file -> g.active <- false
  done

let () = game_loop (load_game "data.json")