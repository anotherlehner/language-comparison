type item = { name : string, description : string }

type room = {
  id : string,
  name : string,
  description : string,
  exits : (string * string) list,
  items : item list
}

datatype command =
    Go of string
  | Look
  | Take of string
  | Drop of string
  | Inventory
  | Quit
  | Unknown

type state = {
  current : string,
  inventory : item list,
  rooms : (string * room) list,
  logs : string list,
  running : bool
}

val initial_world = [
  ("hall", {
    id = "hall",
    name = "Grand Hall",
    description = "A magnificent hall with vaulted ceilings.",
    exits = [("north", "library"), ("east", "armory")],
    items = [{ name = "key", description = "A small brass key with intricate engravings." }]
  }),
  ("library", {
    id = "library",
    name = "Library",
    description = "Towering bookshelves filled with dusty tomes.",
    exits = [("south", "hall")],
    items = [{ name = "book", description = "A spellbook bound in dark leather." }]
  }),
  ("armory", {
    id = "armory",
    name = "Armory",
    description = "Racks of ancient weapons and suits of armor.",
    exits = [("west", "hall")],
    items = [{ name = "shield", description = "A heavy iron shield." }]
  })
]

fun get_room id (rooms : (string * room) list) =
  Option.map #2 (List.find (fn (r_id, _) => r_id = id) rooms)

fun update_room (r as { id, ... } : room) rooms =
  List.map (fn (r_id, room) => if r_id = id then (r_id, r) else (r_id, room)) rooms

fun room_lines ({ name, description, exits, items, ... } : room) =
  let
    val header = "=== " ^ String.map Char.toUpper name ^ " ==="
    val item_str = if null items then []
                   else ["Items here: " ^ String.concatWith ", " (List.map (fn { name, ... } => name) items)]
  in
    [header, description] @ item_str @ ["Exits: " ^ String.concatWith ", " (List.map #1 exits)]
  end

fun add_log msg { current, inventory, rooms, logs, running } =
  { current = current,
    inventory = inventory,
    rooms = rooms,
    logs = logs @ [msg],
    running = running }

fun find_exit dir ({ exits, ... } : room) =
  Option.map #2 (List.find (fn (d, _) => d = dir) exits)

fun partition_item name (items : item list) =
  List.partition (fn { name = item_name, ... } => String.map Char.toLower item_name = name) items

fun enter_room target_id (st as { inventory, rooms, logs, running, ... }) =
  case get_room target_id rooms of
      NONE => add_log "Error: target room invalid." st
    | SOME next_room =>
        let
          val st' = { current = target_id, inventory = inventory,
                      rooms = rooms, logs = logs, running = running }
        in
          List.foldl (fn (l, s) => add_log l s) st' (room_lines next_room)
        end

fun exec_go dir (st as { current, rooms, ... }) =
  case get_room current rooms of
      NONE => add_log "Error: current room invalid." st
    | SOME cur =>
        (case find_exit dir cur of
             NONE => add_log "You cannot go that way." st
           | SOME target_id => enter_room target_id st)

fun exec_look (st as { current, rooms, ... }) =
  case get_room current rooms of
      NONE => st
    | SOME cur => List.foldl (fn (l, s) => add_log l s) st (room_lines cur)

fun exec_take item_name (st as { current, inventory, rooms, logs, running }) =
  case get_room current rooms of
      NONE => st
    | SOME { id, name, description, exits, items } =>
        (case partition_item item_name items of
             ([], _) => add_log ("There is no " ^ item_name ^ " here.") st
           | ((found as { name = found_name, ... }) :: _, rest) =>
               let
                 val updated_room = { id = id, name = name, description = description,
                                      exits = exits, items = rest }
               in
                 add_log ("You picked up the " ^ found_name ^ ".")
                   { current = current, inventory = found :: inventory,
                     rooms = update_room updated_room rooms, logs = logs, running = running }
               end)

fun exec_drop item_name (st as { current, inventory, rooms, logs, running }) =
  case partition_item item_name inventory of
      ([], _) => add_log ("You are not carrying a " ^ item_name ^ ".") st
    | ((found as { name = found_name, ... }) :: _, rest) =>
        (case get_room current rooms of
             NONE => st
           | SOME { id, name, description, exits, items } =>
               let
                 val updated_room = { id = id, name = name, description = description,
                                      exits = exits, items = found :: items }
               in
                 add_log ("You dropped the " ^ found_name ^ ".")
                   { current = current, inventory = rest,
                     rooms = update_room updated_room rooms, logs = logs, running = running }
               end)

fun exec_inventory (st as { inventory, ... }) =
  if null inventory then add_log "Your inventory is empty." st
  else
    List.foldl (fn (l, s) => add_log l s) st
      ("Inventory:" :: List.map (fn { name, description, ... } => "- " ^ name ^ ": " ^ description) inventory)

fun exec_quit ({ current, inventory, rooms, logs, ... } : state) =
  { current = current, inventory = inventory, rooms = rooms,
    logs = logs @ ["Thanks for playing!"], running = false }

fun exec_unknown st =
  add_log "I don't understand that command." st

fun execute cmd st =
  case cmd of
      Go dir => exec_go dir st
    | Look => exec_look st
    | Take item => exec_take item st
    | Drop item => exec_drop item st
    | Inventory => exec_inventory st
    | Quit => exec_quit st
    | Unknown => exec_unknown st

fun parse_cmd input =
  let
    val tokens = String.tokens Char.isSpace (String.map Char.toLower input)
  in
    case tokens of
        ["go", dir] => Go dir
      | ["move", dir] => Go dir
      | ["n"] => Go "north"
      | ["s"] => Go "south"
      | ["e"] => Go "east"
      | ["w"] => Go "west"
      | ["north"] => Go "north"
      | ["south"] => Go "south"
      | ["east"] => Go "east"
      | ["west"] => Go "west"
      | ["look"] => Look
      | ["l"] => Look
      | ["take", item] => Take item
      | ["get", item] => Take item
      | ["drop", item] => Drop item
      | ["inventory"] => Inventory
      | ["inv"] => Inventory
      | ["i"] => Inventory
      | ["quit"] => Quit
      | ["exit"] => Quit
      | _ => Unknown
  end

fun render ({ logs, ... } : state) =
  let
    val width = 72
    val log_height = 16
    val max_logs = log_height - 3
    val visible_logs =
      if length logs > max_logs
      then List.drop (logs, length logs - max_logs)
      else logs
    val empty_count = max_logs - length visible_logs
    fun repeat_char (c, n) =
      String.implode (List.tabulate (n, fn _ => c))
    fun border () = "+" ^ repeat_char (#"-", width - 2) ^ "+"
    fun box_line text =
      let
        val content_width = width - 4
        val clipped =
          if String.size text > content_width
          then String.substring (text, 0, content_width)
          else text
      in
        "| " ^ clipped ^ repeat_char (#" ", content_width - String.size clipped) ^ " |"
      end
  in
    print "\027[2J\027[H";
    print (border () ^ "\n");
    print (box_line " GAME LOG " ^ "\n");
    List.app (fn line => print (box_line line ^ "\n")) visible_logs;
    List.app (fn _ => print (box_line "" ^ "\n")) (List.tabulate (empty_count, fn i => i));
    print (border () ^ "\n");
    print (box_line " INPUT AREA " ^ "\n");
    print (box_line "> " ^ "\n");
    print (border () ^ "\n");
    print "\027[2A\027[3C";
    TextIO.flushOut TextIO.stdOut
  end

val state_ref : state ref = ref {
  current = "hall",
  inventory = [],
  rooms = initial_world,
  logs = [],
  running = true
}

fun timer_step () =
  let
    val st as { running, ... } = !state_ref
  in
    if running then
      let
        val time_str = Date.fmt "%H:%M:%S" (Date.fromTimeLocal (Time.now ()))
        val updated = add_log ("[" ^ time_str ^ "] tick") st
      in
        state_ref := updated;
        render updated
      end
    else ()
  end

fun start_timer () =
  Thread.fork (fn () =>
    let
      fun loop () =
        (OS.Process.sleep (Time.fromSeconds 1);
         timer_step ();
         if #running (!state_ref) then loop () else ())
    in
      loop ()
    end, [])

fun process_input line =
  let
    val clean_input = String.substring (line, 0, String.size line - 1) handle _ => line
    val st = !state_ref
    val logged_st = add_log ("> " ^ clean_input) st
    val cmd = parse_cmd clean_input
    val next_st = execute cmd logged_st
  in
    state_ref := next_st;
    render next_st
  end

fun game_loop () =
  let
    val { running, ... } = !state_ref
  in
    if running then
      case TextIO.inputLine TextIO.stdIn of
          NONE => ()
        | SOME line => (process_input line; game_loop ())
    else ()
  end

fun main () =
  let
    val init_room = valOf (get_room "hall" initial_world)
    val init_logs = ["Welcome to the Adventure!",
                     "Commands: go [direction], look, take [item], drop [item], inventory, quit"]
                    @ room_lines init_room
    val init_state = { current = "hall", inventory = [], rooms = initial_world, logs = init_logs, running = true }
  in
    state_ref := init_state;
    render init_state;
    ignore (start_timer ());
    game_loop ()
  end

val _ = main ()
