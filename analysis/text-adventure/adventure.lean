import Lean
import Std.Data.HashMap

open Lean Std

namespace DungeonAdventure

structure Room where
  description : String
  exits : List (String × String)
  items : List String
  deriving Inhabited, FromJson

structure GameState where
  currentRoom : String
  inventory : List String
  world : HashMap String Room
  messages : HashMap String String
  treasureRoom : String
  active : Bool
  deriving Inhabited

private def words (s : String) : List String :=
  (s.split fun c => c == ' ' || c == '\t' || c == '\n' || c == '\r' || c == '\x0c').filter (!·.isEmpty)

private def titleCase (s : String) : String :=
  String.intercalate " " <| (words s.toLower).map fun w =>
    match w.toList with
    | [] => ""
    | c :: cs => String.mk (c.toUpper :: cs)

private def setExit (exits : List (String × String)) (dir dest : String) : List (String × String) :=
  if exits.any (·.1 == dir) then
    exits.map fun (k, v) => if k == dir then (k, dest) else (k, v)
  else
    exits ++ [(dir, dest)]

private def modifyRoom (st : GameState) (f : Room → Room) : GameState :=
  match st.world.get? st.currentRoom with
  | some r => { st with world := st.world.insert st.currentRoom (f r) }
  | none => st

private def eraseFirst (target : String) : List String → List String
  | [] => []
  | x :: xs => if x == target then xs else x :: eraseFirst target xs

private def curRoom (st : GameState) : Room :=
  st.world.getD st.currentRoom default

private def msg (st : GameState) (key : String) : String :=
  st.messages.getD key ""

private def say (st : GameState) (key value : String) : IO Unit :=
  IO.println ((msg st key).replace "{}" value)

private def showRoom (st : GameState) : IO Unit := do
  let r := curRoom st
  let bar := String.mk (List.replicate 50 '-')
  IO.println bar
  say st "location" st.currentRoom
  IO.println r.description
  if !r.exits.isEmpty then say st "exits" (String.intercalate ", " (r.exits.map Prod.fst))
  if !r.items.isEmpty then say st "items" (String.intercalate ", " r.items)
  IO.println bar

private def finishIfWon (st : GameState) : IO GameState := do
  if st.currentRoom == st.treasureRoom then
    say st "game_over" ""
    say st "win" ""
    pure { st with active := false }
  else
    pure st

private def move (dir : String) (st : GameState) : IO GameState := do
  let r := curRoom st
  let hasOldKey := st.inventory.contains "Old Key"
  let hasMachete := st.inventory.contains "Machete"

  if st.currentRoom == "Entrance Hall" && dir == "east" then
    if hasOldKey then
      say st "door_opens" ""
      let st' := modifyRoom st fun rm => { rm with exits := setExit rm.exits "east" "Storage Room" }
      pure { st' with currentRoom := "Storage Room" }
    else
      say st "door_sealed" ""
      pure st
  else if st.currentRoom == "Storage Room" && hasMachete && hasOldKey &&
      !(r.exits.any (·.1 == "Treasure Chamber")) then
    say st "chest_opens" ""
    let st' := modifyRoom st fun rm => { rm with exits := setExit rm.exits "east" "Treasure Chamber" }
    if dir == "east" then
      finishIfWon { st' with currentRoom := "Treasure Chamber" }
    else
      say st "path_open" ""
      pure st'
  else
    match r.exits.find? (·.1 == dir) with
    | some (_, dest) => finishIfWon { st with currentRoom := dest }
    | none => say st "cannot_go" dir; pure st

private def getItem (rawName : String) (st : GameState) : IO GameState := do
  let item := titleCase rawName
  if (curRoom st).items.contains item then
    say st "picked_up" item
    let st' := modifyRoom st fun r => { r with items := eraseFirst item r.items }
    pure { st' with inventory := st'.inventory ++ [item] }
  else
    say st "no_item" item; pure st

private def dropItem (rawName : String) (st : GameState) : IO GameState := do
  let item := titleCase rawName
  if st.inventory.contains item then
    say st "dropped" item
    let st' := modifyRoom st fun r => { r with items := r.items ++ [item] }
    pure { st' with inventory := eraseFirst item st'.inventory }
  else
    say st "not_carrying" item; pure st

private def showInventory (st : GameState) : IO Unit :=
  if st.inventory.isEmpty then say st "inventory_empty" ""
  else say st "inventory" (String.intercalate ", " st.inventory)

private def withArg (st : GameState) (emptyMsg : String) (args : List String)
    (act : String → GameState → IO GameState) : IO GameState :=
  match args with
  | [] => say st emptyMsg ""; pure st
  | _ => act (String.intercalate " " args) st

private def processCommand (cmd : String) (st : GameState) : IO GameState := do
  match (words cmd).map String.toLower with
  | [] => pure st
  | "quit" :: _ | "exit" :: _ => say st "quit" ""; pure { st with active := false }
  | "go" :: rest => withArg st "go_where" rest move
  | ("get" | "take") :: rest => withArg st "get_what" rest getItem
  | "drop" :: rest => withArg st "drop_what" rest dropItem
  | ["look"] => showRoom st; pure st
  | ["inventory"] | ["i"] => showInventory st; pure st
  | ["help"] => say st "help" ""; pure st
  | _ => say st "unknown" cmd; pure st

private partial def runLoop (st : GameState) : IO Unit := do
  if st.active && st.currentRoom != st.treasureRoom then
    showRoom st
    IO.print (msg st "prompt")
    (← IO.getStdout).flush
    let line ← (← IO.getStdin).getLine
    if !line.isEmpty then
      runLoop (← processCommand line.trim st)

private def parseStringMap (j : Json) : Except String (HashMap String String) := do
  let obj ← j.getObj?
  obj.foldlM (init := {}) fun acc k v => pure (acc.insert k (← v.getStr?))

private def parseRooms (j : Json) : Except String (HashMap String Room) := do
  let obj ← j.getObj?
  obj.foldlM (init := {}) fun acc k v => pure (acc.insert k (← fromJson? (α := Room) v))

private def loadGame (path : System.FilePath := "data.json") : IO GameState := do
  let content ← IO.FS.readFile path
  let parsed : Except String GameState := do
    let root ← Json.parse content
    let messages ← parseStringMap (← root.getObjVal? "messages")
    let world ← parseRooms (← root.getObjVal? "rooms")
    let currentRoom ← (← root.getObjVal? "start").getStr?
    let treasureRoom ← (← root.getObjVal? "treasure_room").getStr?
    pure { currentRoom, inventory := [], world, messages, treasureRoom, active := true }
  match parsed with
  | .ok st => pure st
  | .error err => throw (IO.userError s!"Failed to parse {path}: {err}")

def main : IO Unit := do
  let st ← loadGame "data.json"
  say st "welcome" ""
  say st "goal" ""
  runLoop st

end DungeonAdventure