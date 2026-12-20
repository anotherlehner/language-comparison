open System
open System.Text
open Terminal.Gui
open NStack

type Item =
    | Key
    | Torch
    | Note

type RoomId =
    | Entrance
    | Hallway
    | Library
    | Dungeon
    | Garden

type Room = {
    Id: RoomId
    Description: string
    IsDark: bool
    Items: Item list
    Exits: Map<string, RoomId>
}

type GameState = {
    CurrentRoomId: RoomId
    World: Map<RoomId, Room>
    Inventory: Item list
    IsGameOver: bool
    IsClockPaused: bool
}

type Command =
    | Go of string
    | Take of string
    | Drop of string
    | Look
    | Inventory
    | Help
    | Quit
    | Pause
    | Resume
    | Unknown of string

module GameEngine =
    let createRoom id desc isDark items exits =
        { Id = id; Description = desc; IsDark = isDark; Items = items; Exits = Map.ofList exits }

    let initialWorld =
        [
            Entrance, createRoom Entrance
                "You are at the Entrance. To the North is a dark Hallway. To the South is a Garden."
                false []
                [("north", Hallway); ("south", Garden)]

            Hallway, createRoom Hallway
                "You are in a narrow Hallway. It is dark. To the South is the Entrance. To the East is a Library. To the West is a Dungeon."
                true []
                [("south", Entrance); ("east", Library); ("west", Dungeon)]

            Garden, createRoom Garden
                "You are in a peaceful Garden. Sunlight filters through. To the North is the Entrance."
                false [Torch]
                [("north", Entrance)]

            Library, createRoom Library
                "You are in an ancient Library. Books line the walls. To the West is the Hallway."
                false [Key]
                [("west", Hallway)]

            Dungeon, createRoom Dungeon
                "You are in a damp Dungeon. To the East is the Hallway."
                true []
                [("east", Hallway)]
        ]
        |> Map.ofList

    let initialDescription =
        [ "Welcome to the Dungeon of F#."
          "Find the key to escape."
          "Type 'help' for commands." ]

    let initialState = {
        CurrentRoomId = Entrance
        World = initialWorld
        Inventory = []
        IsGameOver = false
        IsClockPaused = false
    }

    let itemToString item =
        match item with
        | Key -> "Key"
        | Torch -> "Torch"
        | Note -> "Note"

    let stringToItem (str: string) =
        match str.ToLower() with
        | "key" -> Some Key
        | "torch" -> Some Torch
        | "note" -> Some Note
        | _ -> None

    let getCurrentRoom (state: GameState) =
        state.World.[state.CurrentRoomId]

    let describeRoom (state: GameState) =
        let room = getCurrentRoom state
        let section title names =
            match names with
            | [] -> ""
            | _ -> sprintf "\n%s\n  %s" title (String.concat ", " names)
        room.Description
        + section "ITEMS" (List.map itemToString room.Items)
        + section "EXITS" (room.Exits |> Map.toList |> List.map fst)

    let parseCommand (input: string) =
        let parts = input.ToLower().Split(' ', StringSplitOptions.RemoveEmptyEntries) |> Array.toList
        match parts with
        | ["look"] -> Look
        | ["inv"] | ["inventory"] -> Inventory
        | ["help"] -> Help
        | ["quit"] | ["exit"] -> Quit
        | ["pause"] -> Pause
        | ["resume"] -> Resume
        | "go" :: dir :: _ -> Go dir
        | "take" :: item :: _ -> Take item
        | "drop" :: item :: _ -> Drop item
        | _ -> Unknown input

    let commandInventory state =
        let items =
            if state.Inventory.IsEmpty then "Nothing."
            else state.Inventory
                    |> List.map itemToString
                    |> String.concat ", "
        (state, [sprintf "You are carrying: %s" items])

    let commandGo state dir =
        let currentRoom = getCurrentRoom state

        match Map.tryFind dir currentRoom.Exits with
        | Some targetRoomId ->
            let targetRoom = state.World.[targetRoomId]

            if targetRoom.IsDark && not (List.contains Torch state.Inventory) then
                (state, ["It is too dark to enter! You need a light source."])
            else
                let nextState = { state with CurrentRoomId = targetRoomId }
                (nextState, [sprintf "You head %s..." dir; describeRoom nextState])

        | None ->
            (state, ["You can't go that way."])

    let commandTake state itemStr =
        let currentRoom = getCurrentRoom state

        match stringToItem itemStr with
        | Some item ->
            if List.contains item currentRoom.Items then
                let newRoom = { currentRoom with Items = List.filter ((<>) item) currentRoom.Items }
                let newState =
                    { state with
                        World = state.World.Add(currentRoom.Id, newRoom)
                        Inventory = item :: state.Inventory }
                (newState, [sprintf "You picked up the %s." (itemToString item)])
            elif List.contains item state.Inventory then
                (state, ["You already have that."])
            else
                (state, ["You don't see that here."])
        | None ->
             (state, ["That's not an item I recognize."])

    let commandDrop state itemStr =
        match stringToItem itemStr with
        | Some item when List.contains item state.Inventory ->
            let currentRoom = getCurrentRoom state
            let newRoom = { currentRoom with Items = item :: currentRoom.Items }
            ({ state with
                World = state.World.Add(currentRoom.Id, newRoom)
                Inventory = List.filter ((<>) item) state.Inventory },
             [sprintf "You dropped the %s." (itemToString item)])
        | Some item ->
            (state, [sprintf "You aren't carrying the %s." (itemToString item)])
        | None ->
            (state, ["That's not an item I recognize."])

    let processCommand (state: GameState) cmd =
        match cmd with
        | Look -> (state, [describeRoom state])
        | Inventory -> commandInventory state
        | Help -> (state, ["Commands: go [dir], look, inventory, take [item], drop [item], pause, resume, quit"])
        | Quit -> ({ state with IsGameOver = true }, ["Goodbye!"])
        | Pause -> ({ state with IsClockPaused = true }, ["Clock paused."])
        | Resume -> ({ state with IsClockPaused = false }, ["Clock resumed."])
        | Go dir -> commandGo state dir
        | Take itemStr -> commandTake state itemStr
        | Drop itemStr -> commandDrop state itemStr
        | Unknown _ -> (state, ["I don't understand that command."])

[<EntryPoint>]
let main argv =
    Application.Init()

    let blackScheme = new ColorScheme()
    blackScheme.Normal <- Attribute(Color.White, Color.Black)
    blackScheme.Focus <- Attribute(Color.White, Color.Black)
    blackScheme.HotNormal <- Attribute(Color.Gray, Color.Black)
    blackScheme.HotFocus <- Attribute(Color.White, Color.Black)

    let top = Application.Top

    let win = new Window("F# Adventure",
        X = Pos.At(0),
        Y = Pos.At(0),
        Width = Dim.Fill(),
        Height = Dim.Fill())

    win.ColorScheme <- blackScheme


    let logFrame = new FrameView("Adventure Log",
        X = Pos.At(0),
        Y = Pos.At(0),
        Width = Dim.Fill(),
        Height = Dim.Percent(80f))

    logFrame.ColorScheme <- blackScheme

    let logView = new TextView(
        X = Pos.At(0),
        Y = Pos.At(0),
        Width = Dim.Fill(),
        Height = Dim.Fill(),
        ReadOnly = true,
        WordWrap = true,
        ColorScheme = blackScheme,
        CanFocus = false)

    logFrame.Add(logView)

    let inputFrame = new FrameView("Command Input",
        X = Pos.At(0),
        Y = Pos.Percent(80f),
        Width = Dim.Fill(),
        Height = Dim.Fill())

    inputFrame.ColorScheme <- blackScheme

    let promptLabel = new Label(">", X = Pos.At(0), Y = Pos.At(0))

    let inputField = new TextField("",
        X = Pos.Right(promptLabel) + Pos.At(1),
        Y = Pos.At(0),
        Width = Dim.Fill(),
        Height = Dim.Fill())

    inputFrame.Add(promptLabel, inputField)
    win.Add(logFrame, inputFrame)
    top.Add(win)

    let currentState = ref GameEngine.initialState
    let logHistory = new StringBuilder()


    let appendToLog (lines: string list) =
        if logHistory.Length > 0 then logHistory.Append('\n') |> ignore
        logHistory.Append(String.concat "\n" lines) |> ignore
        logView.Text <- ustring.Make(logHistory.ToString())

        if logView.Lines > 0 && logView.Bounds.Height > 0 then
            logView.ScrollTo(max 0 (logView.Lines - logView.Bounds.Height))

    appendToLog GameEngine.initialDescription
    appendToLog [GameEngine.describeRoom !currentState]


    let runClock = async {
        while true do
            do! Async.Sleep 1000

            if not (!currentState).IsClockPaused then
                Application.MainLoop.Invoke(fun () ->
                    appendToLog [ sprintf "[TIME] %s" (DateTime.Now.ToString("HH:mm:ss")) ]
                ) |> ignore
    }

    Async.Start(runClock)

    inputField.add_KeyPress(fun args ->

        if args.KeyEvent.Key = Key.Enter then
            let inputText = inputField.Text.ToString()
            if not (String.IsNullOrWhiteSpace(inputText)) then
                appendToLog [ sprintf "> %s" inputText ]

                let cmd = GameEngine.parseCommand inputText
                let (newState, messages) = GameEngine.processCommand !currentState cmd

                currentState := newState
                appendToLog messages

                inputField.Text <- ustring.Make("")
                args.Handled <- true

                if newState.IsGameOver then
                    Application.RequestStop()

        elif args.KeyEvent.Key = Key.PageUp then
            let scrollPage = max 1 (logView.Bounds.Height - 1)
            let newTop = max 0 (logView.TopRow - scrollPage)
            logView.ScrollTo(newTop)
            args.Handled <- true

        elif args.KeyEvent.Key = Key.PageDown then
            let scrollPage = max 1 (logView.Bounds.Height - 1)
            let maxTopRow = max 0 (logView.Lines - logView.Bounds.Height)
            let newTop = min maxTopRow (logView.TopRow + scrollPage)
            logView.ScrollTo(newTop)
            args.Handled <- true
    )

    Application.Run()
    Application.Shutdown()
    0
