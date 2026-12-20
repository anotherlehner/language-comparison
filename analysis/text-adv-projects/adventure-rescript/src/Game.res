type roomId = Library | Hallway | DeadEnd | Vault

type room = {
  name: string,
  description: string,
  exits: array<(string, roomId)>,
}

type state = {
  current: roomId,
  inventory: array<string>,
  items: array<(roomId, string)>,
}

let initialState = {
  current: Library,
  inventory: ["lantern"],
  items: [(Library, "old book"), (DeadEnd, "rusty key")],
}

let room = id =>
  switch id {
  | Library => {
      name: "Dusty Library",
      description: "You are in a forgotten corner of a vast, dusty library. Moonlight filters through a high window, illuminating motes of dust dancing in the air. There is a heavy wooden door to the north.",
      exits: [("north", Hallway)],
    }
  | Hallway => {
      name: "Narrow Hallway",
      description: "A narrow, dark hallway stretching east and west. The air smells damp and metallic. You can see the library behind you.",
      exits: [("south", Library), ("east", Vault), ("west", DeadEnd)],
    }
  | DeadEnd => {
      name: "Dead End",
      description: "This passage ends abruptly in a solid brick wall. There is a small, glittering object on the floor.",
      exits: [("east", Hallway)],
    }
  | Vault => {
      name: "The Vault Interior",
      description: "You are inside the cold, empty vault. You have successfully completed the adventure!",
      exits: [],
    }
  }

let describe = state => {
  let current = room(state.current)
  let exits = current.exits->Array.map(((direction, _)) => direction)->Array.join(", ")
  let items = state.items
  ->Array.filter(((location, _)) => location == state.current)
  ->Array.map(((_, item)) => item)
  ->Array.join(", ")
  let inventory = state.inventory->Array.join(", ")
  "\n--- {yellow-fg}" ++ current.name ++ "{/yellow-fg} ---\n" ++ current.description ++
  "\nExits: " ++ (if exits == "" {"None"} else {exits}) ++
  "\nItems: " ++ (if items == "" {"None"} else {items}) ++
  "\nInventory: " ++ (if inventory == "" {"nothing"} else {inventory})
}

let move = (state, direction) =>
  switch room(state.current).exits->Array.find(((exit, _)) => exit == direction) {
  | None => (state, "You can't go that way.", false)
  | Some((_, Vault)) if !(state.inventory->Array.includes("rusty key")) =>
    (state, "The heavy vault door is locked. You need a key to continue.", false)
  | Some((_, destination)) =>
    let next = {...state, current: destination}
    let message = if destination == Vault {
      "The rusty key opens the vault!\n" ++ describe(next) ++ "\n*** GAME OVER: SUCCESS! ***"
    } else {
      "You head " ++ direction ++ "." ++ describe(next)
    }
    (next, message, false)
  }

let take = (state, item) => {
  if item == "" {
    (state, "Take what?", false)
  } else if state.items->Array.some(((location, name)) => location == state.current && name == item) {
    let next = {
      ...state,
      items: state.items->Array.filter(((location, name)) => location != state.current || name != item),
      inventory: state.inventory->Array.concat([item]),
    }
    (next, "You pick up the " ++ item ++ " and add it to your inventory.", false)
  } else {
    (state, "You don't see a " ++ item ++ " here.", false)
  }
}

let drop = (state, item) => {
  if item == "" {
    (state, "Drop what?", false)
  } else if state.inventory->Array.includes(item) {
    let next = {
      ...state,
      inventory: state.inventory->Array.filter(name => name != item),
      items: state.items->Array.concat([(state.current, item)]),
    }
    (next, "You drop the " ++ item ++ ".", false)
  } else {
    (state, "You aren't carrying a " ++ item ++ ".", false)
  }
}

let handle = (state, input) => {
  let parts = input->String.trim->String.toLowerCase->String.split(" ")->Array.filter(part => part != "")
  let command = parts->Array.get(0)->Option.getOr("")
  let argument = parts->Array.slice(~start=1)->Array.join(" ")
  switch command {
  | "" => (state, "", false)
  | "quit" | "exit" | "q" => (state, "Farewell, adventurer! Thanks for playing.", true)
  | "help" | "?" | "commands" =>
    (state, "Commands: go <direction>, look, take <item>, drop <item>, inventory, quit", false)
  | "look" | "l" => (state, describe(state), false)
  | "inventory" | "inv" | "i" =>
    let items = state.inventory->Array.join(", ")
    (state, "Your inventory: " ++ (if items == "" {"nothing"} else {items}), false)
  | "go" | "move" | "walk" =>
    if argument == "" {(state, "Go where?", false)} else {move(state, argument)}
  | "north" | "south" | "east" | "west" => move(state, command)
  | "take" | "get" | "pick" => take(state, argument)
  | "drop" => drop(state, argument)
  | _ => (state, "Unknown command. Type 'help' for commands.", false)
  }
}
