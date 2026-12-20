open System
open System.Text
open Terminal.Gui
open NStack
open FSharp.Data

type Item = string
type RoomId = string
type Exit = { Direction: string; To: RoomId }

type Room =
    { Id: RoomId
      Description: string
      IsDark: bool
      Items: Item list
      Exits: Exit list }

type GameState =
    { CurrentRoomId: RoomId
      World: Map<RoomId, Room>
      Inventory: Item list
      IsGameOver: bool
      IsClockPaused: bool }

type Command =
    | Go of string
    | Take of string
    | Look
    | Inventory
    | Help
    | Quit
    | Pause
    | Resume
    | Unknown of string

type Rooms = JsonProvider<"rooms.json">

module GameEngine =

    let defaultRoomId = "Entrance"

    let initialDescription =
        [ "Welcome to the Dungeon of F#."
          "Find the key to escape."
          "Type 'help' for commands." ]

    let createInitialState world =
        match Map.tryFind defaultRoomId world with
        | Some _ ->
            { CurrentRoomId = defaultRoomId
              World = world
              Inventory = []
              IsGameOver = false
              IsClockPaused = false }
        | None ->
            // Handle error if the default starting room isn't found
            failwith (sprintf "Initial room ID '%s' not found in the loaded world data." defaultRoomId)

    // -- Helpers --

    // Updated to use the string type for Item
    let itemToString (item: Item) = item

    let stringToItem (str: string) =
        // Only recognize items used in the game logic (Key, Torch, Note)
        match str.ToLower() with
        | "key" -> Some "Key"
        | "torch" -> Some "Torch"
        | "note" -> Some "Note"
        | _ -> None

    let getCurrentRoom (state: GameState) = state.World.[state.CurrentRoomId]

    let describeRoom (state: GameState) =
        let room = getCurrentRoom state
        let desc = room.Description

        let itemsStr =
            if room.Items.IsEmpty then
                ""
            else
                let names = room.Items |> List.map itemToString |> String.concat ", "
                sprintf "\nITEMS\n  %s" names

        let exitsStr =
            if room.Exits.IsEmpty then
                ""
            else
                let names =
                    room.Exits |> List.map (fun exit -> exit.Direction) |> String.concat ", "

                sprintf "\nEXITS\n  %s" names

        desc + itemsStr + exitsStr

    let parseCommand (input: string) =
        let parts =
            input.ToLower().Split(' ', StringSplitOptions.RemoveEmptyEntries)
            |> Array.toList

        match parts with
        | [ "look" ] -> Look
        | [ "inv" ]
        | [ "inventory" ] -> Inventory
        | [ "help" ] -> Help
        | [ "quit" ]
        | [ "exit" ] -> Quit
        | [ "pause" ] -> Pause
        | [ "resume" ] -> Resume
        | "go" :: dir :: _ -> Go dir
        | "take" :: item :: _ -> Take item
        | _ -> Unknown input

    // -- Command Handlers --

    let commandLook state = (state, [ describeRoom state ])

    let commandInventory state =
        let items =
            if state.Inventory.IsEmpty then
                "Nothing."
            else
                state.Inventory |> List.map itemToString |> String.concat ", "

        (state, [ sprintf "You are carrying: %s" items ])

    let commandHelp state =
        (state, [ "Commands: go [dir], look, inventory, take [item], pause, resume, quit" ])

    let commandQuit state =
        ({ state with IsGameOver = true }, [ "Goodbye!" ])

    let commandPause state =
        ({ state with IsClockPaused = true }, [ "Clock paused." ])

    let commandResume state =
        ({ state with IsClockPaused = false }, [ "Clock resumed." ])

    let commandGo state dir =
        let currentRoom = getCurrentRoom state

        // 1. Use List.tryPick to iterate and stop on the first successful match (Some)
        let resultOption =
            currentRoom.Exits
            |> List.tryPick (fun exit ->
                // Check if the exit direction matches AND the target room exists in the World map
                if dir = exit.Direction && Map.containsKey exit.To state.World then

                    // --- Logic for a found and valid path ---
                    let targetRoom = state.World.[exit.To]
                    let hasLight = List.contains "Torch" state.Inventory

                    let newState, messages =
                        // 2. Check for the "darkness" condition
                        if targetRoom.IsDark && not hasLight then
                            (state, [ "It is too dark to enter! You need a light source." ])
                        else
                            // Successful move: create the new state
                            let movedState = { state with CurrentRoomId = exit.To }
                            (movedState, [ sprintf "You head %s..." exit.To; describeRoom movedState ])

                    // Return the result wrapped in Some. This stops the iteration immediately.
                    Some(newState, messages)
                else
                    // Return None. This tells tryPick to continue to the next element.
                    None)

        // 3. Pattern match on the result
        match resultOption with
        | Some(newState, messages) ->
            // A matching exit was found and processed (either successfully moved or blocked by darkness)
            (newState, messages)

        | None ->
            // The list was fully traversed, and no exit matched the direction
            (state, [ "You can't go that way." ])

    let commandTake state itemStr =
        let currentRoom = getCurrentRoom state

        match stringToItem itemStr with
        | Some item ->
            if List.contains item currentRoom.Items then
                // 1. Remove from Room
                let newRoomItems = currentRoom.Items |> List.filter (fun i -> i <> item)

                let newRoom =
                    { currentRoom with
                        Items = newRoomItems }

                // 2. Update World
                let newWorld = state.World.Add(currentRoom.Id, newRoom)

                // 3. Add to Inventory
                let newInventory = item :: state.Inventory

                let newState =
                    { state with
                        World = newWorld
                        Inventory = newInventory }

                (newState, [ sprintf "You picked up the %s." (itemToString item) ])
            elif List.contains item state.Inventory then
                (state, [ "You already have that." ])
            else
                (state, [ "You don't see that here." ])
        | None -> (state, [ "That's not an item I recognize." ])

    let commandUnknown state _ =
        (state, [ "I don't understand that command." ])

    let processCommand (state: GameState) cmd =
        match cmd with
        | Look -> commandLook state
        | Inventory -> commandInventory state
        | Help -> commandHelp state
        | Quit -> commandQuit state
        | Pause -> commandPause state
        | Resume -> commandResume state
        | Go dir -> commandGo state dir
        | Take itemStr -> commandTake state itemStr
        | Unknown input -> commandUnknown state input

// ==========================================
// 4. UI IMPLEMENTATION (UPDATED INITIALIZATION)
// ==========================================

let providerToExit (exit: Rooms.Exit) : Exit =
    { Direction = exit.Direction
      To = exit.To }

let providerToRoom (room: Rooms.Root) : Room =
    { Id = room.Id
      Description = room.Description
      IsDark = room.IsDark
      Items = room.Items |> Array.toList
      Exits = room.Exits |> Array.toList |> List.map (fun exit -> providerToExit exit) }

[<EntryPoint>]
let main argv =
    // --- 1. Load Game Data ---
    // let worldResult = DataLoaders.loadRooms "rooms.json"
    let roomData = Rooms.Load("rooms.json")

    let worldResult =
        roomData
        |> Array.toList
        |> List.map (fun room -> (room.Id, providerToRoom room))
        |> Map.ofList

    let initialState = GameEngine.createInitialState worldResult

    // --- 2. Initialize UI ---
    Application.Init()

    // ... (rest of the UI setup is the same)

    // -- Custom Color Scheme (Black Background) --
    let blackScheme = new ColorScheme()
    blackScheme.Normal <- Attribute(Color.White, Color.Black)
    blackScheme.Focus <- Attribute(Color.White, Color.Black)
    blackScheme.HotNormal <- Attribute(Color.Gray, Color.Black)
    blackScheme.HotFocus <- Attribute(Color.White, Color.Black)

    // -- Layout Definitions --
    let top = Application.Top

    let win =
        new Window("F# Adventure", X = Pos.At(0), Y = Pos.At(0), Width = Dim.Fill(), Height = Dim.Fill())

    // Apply scheme to main window
    win.ColorScheme <- blackScheme

    // 1. Log Section
    let logFrame =
        new FrameView("Adventure Log", X = Pos.At(0), Y = Pos.At(0), Width = Dim.Fill(), Height = Dim.Percent(80f))

    // Apply scheme to frame
    logFrame.ColorScheme <- blackScheme

    let logView =
        new TextView(
            X = Pos.At(0),
            Y = Pos.At(0),
            Width = Dim.Fill(),
            Height = Dim.Fill(),
            ReadOnly = true,
            WordWrap = true,
            ColorScheme = blackScheme, // Apply scheme to view
            CanFocus = false
        )

    logFrame.Add(logView)

    // 2. Input Section
    let inputFrame =
        new FrameView("Command Input", X = Pos.At(0), Y = Pos.Percent(80f), Width = Dim.Fill(), Height = Dim.Fill())

    // Apply scheme to frame
    inputFrame.ColorScheme <- blackScheme

    let promptLabel = new Label(">", X = Pos.At(0), Y = Pos.At(0))

    let inputField =
        new TextField(
            "",
            X = Pos.Right(promptLabel) + Pos.At(1),
            Y = Pos.At(0),
            Width = Dim.Fill(),
            Height = Dim.Fill()
        )

    inputFrame.Add(promptLabel, inputField)
    win.Add(logFrame, inputFrame)
    top.Add(win)

    // -- State Containers --
    let currentState = ref initialState // Initialize with the loaded state
    let logHistory = new StringBuilder()

    // Helper to update text log
    let appendToLog (lines: string list) =
        let textToAdd = String.concat "\n" lines

        if logHistory.Length > 0 then
            logHistory.Append("\n" + textToAdd) |> ignore
        else
            logHistory.Append(textToAdd) |> ignore

        logView.Text <- ustring.Make(logHistory.ToString())

        // Auto-scroll to bottom
        let lineCount = logView.Lines
        let visibleHeight = logView.Bounds.Height

        if lineCount > 0 && visibleHeight > 0 then
            let newTop = max 0 (lineCount - visibleHeight)
            logView.ScrollTo(newTop)

    // Render initial state
    appendToLog GameEngine.initialDescription
    appendToLog [ GameEngine.describeRoom !currentState ]

    // -- Async Clock Task --
    let runClock =
        async {
            while true do
                do! Async.Sleep 1000
                // Check if clock is paused in the current state
                if not (!currentState).IsClockPaused then
                    Application.MainLoop.Invoke(fun () ->
                        appendToLog [ sprintf "[TIME] %s" (DateTime.Now.ToString("HH:mm:ss")) ])
                    |> ignore
        }
    // Start the clock on a background thread
    Async.Start(runClock)

    // -- Event Handling --

    inputField.add_KeyPress (fun args ->
        // 1. Handle Command Entry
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

        // 2. Handle PageUp (Scroll Back)
        else if args.KeyEvent.Key = Key.PageUp then
            let scrollPage = max 1 (logView.Bounds.Height - 1)
            let newTop = max 0 (logView.TopRow - scrollPage)
            logView.ScrollTo(newTop)
            args.Handled <- true

        // 3. Handle PageDown (Scroll Forward)
        else if args.KeyEvent.Key = Key.PageDown then
            let scrollPage = max 1 (logView.Bounds.Height - 1)
            let maxTopRow = max 0 (logView.Lines - logView.Bounds.Height)
            let newTop = min maxTopRow (logView.TopRow + scrollPage)
            logView.ScrollTo(newTop)
            args.Handled <- true)

    Application.Run()
    Application.Shutdown()
    0
