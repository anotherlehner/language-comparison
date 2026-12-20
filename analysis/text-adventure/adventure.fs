module DungeonAdventure

open System
open System.IO
open System.Text.Json

type Room = { Description: string; Exits: (string * string) list; Items: string list }

type GameState = {
    CurrentRoom: string
    Inventory: string list
    World: Map<string, Room>
    Messages: Map<string, string>
    TreasureRoom: string
    Active: bool
}

let private props (e: JsonElement) = [ for p in e.EnumerateObject() -> p.Name, p.Value ]
let private str (e: JsonElement) = e.GetString()
let private words (s: string) = s.Split([| ' '; '\t'; '\n'; '\r'; '\012' |], StringSplitOptions.RemoveEmptyEntries) |> Array.toList

let private titleCase s =
    words (s.ToLowerInvariant())
    |> List.map (fun w -> string (Char.ToUpperInvariant w[0]) + w[1..])
    |> String.concat " "

let private setExit exits dir dest =
    (dir, dest) :: List.filter (fun (d, _) -> d <> dir) exits

let private editRoom world name f =
    Map.add name (f world[name]) world

let rec private removeFirst target = function
    | [] -> []
    | x :: xs when x = target -> xs
    | x :: xs -> x :: removeFirst target xs

let private say st key arg =
    printfn "%s" (st.Messages[key].Replace("{}", arg))

let private show st =
    let r = st.World[st.CurrentRoom]
    let bar = String('-', 50)
    printfn "%s" bar
    say st "location" st.CurrentRoom
    printfn "%s" r.Description
    if not r.Exits.IsEmpty then say st "exits" (r.Exits |> List.map fst |> String.concat ", ")
    if not r.Items.IsEmpty then say st "items" (String.concat ", " r.Items)
    printfn "%s" bar

let private checkWin st =
    if st.CurrentRoom = st.TreasureRoom then
        say st "game_over" ""
        say st "win" ""
        { st with Active = false }
    else st

let private unlockEast target openMsg st =
    say st openMsg ""
    let world = editRoom st.World st.CurrentRoom (fun r -> { r with Exits = setExit r.Exits "east" target })
    { st with World = world }

let private stepTo dest st =
    checkWin { st with CurrentRoom = dest }

let private move dir st =
    let r = st.World[st.CurrentRoom]
    let has item = List.contains item st.Inventory
    let alreadyLeadsTo target = List.exists (fun (_, d) -> d = target) r.Exits

    match st.CurrentRoom, dir with
    | "Entrance Hall", "east" when has "Old Key" ->
        stepTo "Storage Room" (unlockEast "Storage Room" "door_opens" st)
    | "Entrance Hall", "east" ->
        say st "door_sealed" ""
        st
    | "Storage Room", _ when has "Machete" && has "Old Key" && not (alreadyLeadsTo "Treasure Chamber") ->
        let st' = unlockEast "Treasure Chamber" "chest_opens" st
        if dir = "east" then stepTo "Treasure Chamber" st'
        else say st' "path_open" ""; st'
    | _ ->
        match List.tryFind (fun (d, _) -> d = dir) r.Exits with
        | Some (_, dest) -> stepTo dest st
        | None -> say st "cannot_go" dir; st

let private transferToInv fromInv emptyMsg okMsg raw st =
    let item = titleCase raw
    let room = st.World[st.CurrentRoom]
    let source = if fromInv then st.Inventory else room.Items
    if not (List.contains item source) then
        say st emptyMsg item
        st
    else
        say st okMsg item
        let inv, roomItems =
            if fromInv then removeFirst item st.Inventory, room.Items @ [ item ]
            else st.Inventory @ [ item ], removeFirst item room.Items
        { st with Inventory = inv; World = editRoom st.World st.CurrentRoom (fun r -> { r with Items = roomItems }) }

let private step (cmd: string) st =
    match words (cmd.ToLowerInvariant()) with
    | [] -> st
    | ("quit" | "exit") :: _ -> say st "quit" ""; { st with Active = false }
    | "go" :: dir :: _ -> move dir st
    | [ "go" ] -> say st "go_where" ""; st
    | [ "get" | "take" ] -> say st "get_what" ""; st
    | ("get" | "take") :: xs -> transferToInv false "no_item" "picked_up" (String.concat " " xs) st
    | [ "drop" ] -> say st "drop_what" ""; st
    | "drop" :: xs -> transferToInv true "not_carrying" "dropped" (String.concat " " xs) st
    | [ "look" ] -> show st; st
    | [ "inventory" | "i" ] ->
        if st.Inventory.IsEmpty then say st "inventory_empty" ""
        else say st "inventory" (String.concat ", " st.Inventory)
        st
    | [ "help" ] -> say st "help" ""; st
    | _ -> say st "unknown" cmd; st

let private load () =
    use doc = JsonDocument.Parse(File.ReadAllText("data.json"))
    let root = doc.RootElement
    let rooms =
        root.GetProperty("rooms")
        |> props
        |> List.map (fun (name, v) ->
            name, {
                Description = str (v.GetProperty("description"))
                Exits = v.GetProperty("exits") |> props |> List.map (fun (k, t) -> k, str t)
                Items = [ for i in v.GetProperty("items").EnumerateArray() -> str i ]
            })
        |> Map.ofList

    {
        CurrentRoom = str (root.GetProperty("start"))
        Inventory = []
        World = rooms
        Messages = root.GetProperty("messages") |> props |> List.map (fun (k, v) -> k, str v) |> Map.ofList
        TreasureRoom = str (root.GetProperty("treasure_room"))
        Active = true
    }

let rec private run st =
    if st.Active then
        show st
        printf "%s" st.Messages["prompt"]
        Console.Out.Flush()
        match Console.ReadLine() with
        | null -> ()
        | line -> run (step (line.Trim()) st)

let init = load ()
say init "welcome" ""
say init "goal" ""
run init