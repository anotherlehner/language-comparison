type room = {desc : string, exits : (string * string) list, items : string list}
type state =
  { current : string, inventory : string list, world : (string * room) list
  , messages : (string * string) list, treasure : string, active : bool }

(* Association-list and JSON helpers *)
fun assoc err k xs =
  case List.find (fn (x, _) => x = k) xs of SOME (_, v) => v | NONE => raise Fail err

fun lookup (Object fs) k = assoc "missing field" k fs
  | lookup _ _ = raise Fail "expected object"

fun asString (String s) = s | asString _ = raise Fail "expected string"
fun asObject (Object fs) = fs | asObject _ = raise Fail "expected object"
fun asArray (Array vs) = vs | asArray _ = raise Fail "expected array"
val getString = asString oo lookup

(* String & list utilities using Basis Library *)
val join = String.concatWith

fun titleCase text =
  let
    fun cap w =
      case String.explode (String.map Char.toLower w) of
          [] => ""
        | c :: cs => String.implode (Char.toUpper c :: cs)
  in
    join " " (map cap (String.tokens Char.isSpace text))
  end

val trim =
  Substring.string o Substring.dropr Char.isSpace o Substring.dropl Char.isSpace o Substring.full

fun replacePlaceholder tmpl v =
  let
    fun go [] acc = String.concat (rev acc)
      | go (#"{" :: #"}" :: cs) acc = go cs (v :: acc)
      | go (c :: cs) acc = go cs (str c :: acc)
  in
    go (String.explode tmpl) []
  end

fun removeFirst _ [] = []
  | removeFirst x (y :: ys) = if x = y then ys else y :: removeFirst x ys

fun setAssoc k v [] = [(k, v)]
  | setAssoc k v ((k', v') :: xs) =
      if k = k' then (k, v) :: xs else (k', v') :: setAssoc k v xs

fun updateRoom id f =
  map (fn (n, r) => (n, if n = id then f r else r))

(* State helpers *)
fun withState ({messages, treasure, ...} : state) current inventory world active : state =
  { current = current, inventory = inventory, world = world
  , messages = messages, treasure = treasure, active = active }

fun message (s : state) k = assoc "missing message" k (#messages s)
fun say s k v = print (replacePlaceholder (message s k) v ^ "\n")
fun sayList s k vs = if null vs then () else say s k (join ", " vs)
fun currentRoom (s : state) = assoc "missing room" (#current s) (#world s)
fun hasItem (s : state) item = List.exists (fn x => x = item) (#inventory s)

fun displayStatus (s as {current, ...} : state) =
  let
    val {desc, exits, items} = currentRoom s
    val bar = CharVector.tabulate (50, fn _ => #"-") ^ "\n"
  in
    print bar;
    say s "location" current;
    print (desc ^ "\n");
    sayList s "exits" (map #1 exits);
    sayList s "items" items;
    print bar
  end

fun checkWin (s as {current, inventory, world, treasure, ...} : state) =
  if current = treasure then
    (say s "game_over" ""; say s "win" ""; withState s current inventory world false)
  else s

fun enterRoom dest (s as {inventory, world, active, ...} : state) =
  checkWin (withState s dest inventory world active)

(* Game actions *)
fun move dir (s as {current, inventory, world, active, ...} : state) =
  let
    val room as {desc, exits, items} = currentRoom s
    fun addExit k v =
      updateRoom current (fn _ => {desc = desc, exits = setAssoc k v exits, items = items}) world
  in
    if current = "Entrance Hall" andalso dir = "east" then
      if hasItem s "Old Key" then
        (say s "door_opens" "";
         withState s "Storage Room" inventory (addExit "east" "Storage Room") active)
      else (say s "door_sealed" ""; s)
    else if current = "Storage Room"
      andalso hasItem s "Machete" andalso hasItem s "Old Key"
      andalso not (List.exists (fn (e, _) => e = "Treasure Chamber") exits) then
      let
        val opened = withState s current inventory (addExit "east" "Treasure Chamber") active
      in
        say s "chest_opens" "";
        if dir = "east" then enterRoom "Treasure Chamber" opened
        else (say s "path_open" ""; opened)
      end
    else
      case List.find (fn (e, _) => e = dir) exits of
          SOME (_, dest) => enterRoom dest s
        | NONE => (say s "cannot_go" dir; s)
  end

fun transferItem taking name (s as {current, inventory, world, active, ...} : state) =
  let
    val item = titleCase name
    val {desc, exits, items} = currentRoom s
    val src = if taking then items else inventory
  in
    if List.exists (fn x => x = item) src then
      let
        val inv' = if taking then inventory @ [item] else removeFirst item inventory
        val items' = if taking then removeFirst item items else items @ [item]
        val world' = updateRoom current (fn _ => {desc = desc, exits = exits, items = items'}) world
      in
        say s (if taking then "picked_up" else "dropped") item;
        withState s current inv' world' active
      end
    else (say s (if taking then "no_item" else "not_carrying") item; s)
  end

fun handleItem taking [] s = (say s (if taking then "get_what" else "drop_what") ""; s)
  | handleItem taking items s = transferItem taking (join " " items) s

fun showInventory (s as {inventory, ...} : state) =
  if null inventory then say s "inventory_empty" ""
  else say s "inventory" (join ", " inventory)

fun quitGame (s as {current, inventory, world, ...} : state) =
  (say s "quit" ""; withState s current inventory world false)

fun process input s =
  case map (String.map Char.toLower) (String.tokens Char.isSpace input) of
      [] => s
    | ("quit" | "exit") :: _ => quitGame s
    | "go" :: dir :: _ => move dir s
    | ["go"] => (say s "go_where" ""; s)
    | ("get" | "take") :: items => handleItem true items s
    | "drop" :: items => handleItem false items s
    | "look" :: _ => (displayStatus s; s)
    | ("inventory" | "i") :: _ => (showInventory s; s)
    | "help" :: _ => (say s "help" ""; s)
    | _ => (say s "unknown" input; s)

fun gameLoop (s as {current, treasure, active, ...} : state) =
  if not active orelse current = treasure then ()
  else
    (displayStatus s;
     print (message s "prompt");
     TextIO.flushOut TextIO.stdOut;
     case TextIO.inputLine TextIO.stdIn of
         NONE => ()
       | SOME line => gameLoop (process (trim line) s))

fun loadGame path =
  let
    val f = TextIO.openIn path
    val data = parseJson (TextIO.inputAll f) before TextIO.closeIn f
    fun mapObj f obj = map (fn (k, v) => (k, f v)) (asObject obj)
    fun parseRoom v =
      { desc = getString v "description"
      , exits = mapObj asString (lookup v "exits")
      , items = map asString (asArray (lookup v "items")) }
  in
    { current = getString data "start", inventory = []
    , world = mapObj parseRoom (lookup data "rooms")
    , messages = mapObj asString (lookup data "messages")
    , treasure = getString data "treasure_room", active = true }
  end

val () =
  let val initial = loadGame "data.json"
  in say initial "welcome" ""; say initial "goal" ""; gameLoop initial end