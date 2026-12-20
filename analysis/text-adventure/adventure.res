type room = {description: string, exits: array<(string, string)>, items: array<string>}
type state = {
  currentRoom: string,
  rooms: Belt.Map.String.t<room>,
  inventory: array<string>,
  active: bool,
}
type nodeStream
type readline
type readlineOptions = {input: nodeStream, output: nodeStream}

@module("node:fs") external readFileSync: (string, string) => string = "readFileSync"
@module("node:process") external stdin: nodeStream = "stdin"
@module("node:process") external stdout: nodeStream = "stdout"
@module("node:readline") external createInterface: readlineOptions => readline = "createInterface"
@send external question: (readline, string, string => unit) => unit = "question"
@send external close: readline => unit = "close"

let objectDict = value => value->Js.Json.decodeObject->Option.getExn
let objectEntries = value => objectDict(value)->Js.Dict.entries
let get = (value, key) => Js.Dict.get(objectDict(value), key)->Option.getExn
let asString = value => value->Js.Json.decodeString->Option.getExn
let asArray = value => value->Js.Json.decodeArray->Option.getExn

let data = readFileSync("data.json", "utf8")->Js.Json.parseExn
let messages = get(data, "messages")
let start = asString(get(data, "start"))
let treasure = asString(get(data, "treasure_room"))
let input = createInterface({input: stdin, output: stdout})
let rule = "-"->Js.String2.repeat(50)

let say = (key, value) => {
  let template = asString(get(messages, key))
  Js.log(template->Js.String2.split("{}")->Js.Array2.joinWith(value))
}
let reply = (state, key) => {
  say(key, "")
  state
}
let roomAt = (state, id) => Belt.Map.String.get(state.rooms, id)->Option.getExn
let currentRoom = state => roomAt(state, state.currentRoom)
let updateRoom = (state, update) => {
  let room = update(currentRoom(state))
  {...state, rooms: Belt.Map.String.set(state.rooms, state.currentRoom, room)}
}
let hasAll = (items, wanted) => wanted->Js.Array2.every(item => Js.Array2.includes(items, item))

let titleCase = value =>
  value
  ->Js.String2.toLowerCase
  ->Js.String2.split(" ")
  ->Js.Array2.filter(word => word != "")
  ->Js.Array2.map(word => {
    let first = Js.String2.slice(word, ~from=0, ~to_=1)
    let rest = Js.String2.sliceToEnd(word, ~from=1)
    Js.String2.toUpperCase(first) ++ rest
  })
  ->Js.Array2.joinWith(" ")

let removeFirst = (items, item) => {
  let removed = ref(false)
  items->Js.Array2.filter(existing => {
    let skip = !removed.contents && existing == item
    if skip {
      removed.contents = true
    }
    !skip
  })
}

let setExit = (exits, direction, destination) =>
  if Js.Array2.some(exits, ((key, _)) => key == direction) {
    exits->Js.Array2.map(((key, target)) => (key, key == direction ? destination : target))
  } else {
    Js.Array2.concat(exits, [(direction, destination)])
  }

let displayStatus = state => {
  let room = currentRoom(state)
  Js.log(rule)
  say("location", state.currentRoom)
  Js.log(room.description)
  if Js.Array2.length(room.exits) > 0 {
    let directions = room.exits->Js.Array2.map(((direction, _)) => direction)
    say("exits", Js.Array2.joinWith(directions, ", "))
  }
  if Js.Array2.length(room.items) > 0 {
    say("items", Js.Array2.joinWith(room.items, ", "))
  }
  Js.log(rule)
}

let win = state =>
  if state.currentRoom == treasure {
    say("game_over", "")
    say("win", "")
    close(input)
    {...state, active: false}
  } else {
    state
  }

let move = (state, direction) => {
  let room = currentRoom(state)
  let carrying = wanted => hasAll(state.inventory, wanted)
  let moveTo = (state, destination) => {
    let opened = updateRoom(state, room => {
      ...room,
      exits: setExit(room.exits, "east", destination),
    })
    {...opened, currentRoom: destination}
  }
  if state.currentRoom == "Entrance Hall" && direction == "east" {
    if carrying(["Old Key"]) {
      say("door_opens", "")
      moveTo(state, "Storage Room")
    } else {
      reply(state, "door_sealed")
    }
  } else if (
    state.currentRoom == "Storage Room" &&
    carrying(["Machete", "Old Key"]) &&
    !Js.Array2.some(room.exits, ((exit, _)) => exit == "Treasure Chamber")
  ) {
    say("chest_opens", "")
    if direction == "east" {
      win(moveTo(state, "Treasure Chamber"))
    } else {
      let opened = updateRoom(state, room => {
        ...room,
        exits: setExit(room.exits, "east", "Treasure Chamber"),
      })
      reply(opened, "path_open")
    }
  } else {
    switch Js.Array2.find(room.exits, ((exit, _)) => exit == direction) {
    | Some((_, destination)) => win({...state, currentRoom: destination})
    | None =>
      say("cannot_go", direction)
      state
    }
  }
}

let getItem = (state, name) => {
  let item = titleCase(name)
  if Js.Array2.includes(currentRoom(state).items, item) {
    say("picked_up", item)
    let updated = updateRoom(state, room => {...room, items: removeFirst(room.items, item)})
    {...updated, inventory: Js.Array2.concat(state.inventory, [item])}
  } else {
    say("no_item", item)
    state
  }
}

let dropItem = (state, name) => {
  let item = titleCase(name)
  if Js.Array2.includes(state.inventory, item) {
    say("dropped", item)
    let updated = updateRoom(state, room => {...room, items: Js.Array2.concat(room.items, [item])})
    {...updated, inventory: removeFirst(state.inventory, item)}
  } else {
    say("not_carrying", item)
    state
  }
}

let process = (state, command) => {
  let words =
    command
    ->Js.String2.trim
    ->Js.String2.replaceByRe(/\s+/g, " ")
    ->Js.String2.toLowerCase
    ->Js.String2.split(" ")
  let action = words->Belt.Array.get(0)->Option.getOr("")
  let argument = words->Js.Array2.sliceFrom(1)->Js.Array2.joinWith(" ")
  let target = words->Belt.Array.get(1)->Option.getOr("")
  switch action {
  | "quit" | "exit" =>
    say("quit", "")
    close(input)
    {...state, active: false}
  | "go" if argument == "" => reply(state, "go_where")
  | "go" => move(state, target)
  | "get" | "take" if argument == "" => reply(state, "get_what")
  | "get" | "take" => getItem(state, argument)
  | "drop" if argument == "" => reply(state, "drop_what")
  | "drop" => dropItem(state, argument)
  | "look" =>
    displayStatus(state)
    state
  | "inventory" | "i" =>
    if Js.Array2.length(state.inventory) == 0 {
      say("inventory_empty", "")
    } else {
      say("inventory", Js.Array2.joinWith(state.inventory, ", "))
    }
    state
  | "help" => reply(state, "help")
  | "" => state
  | _ =>
    say("unknown", command)
    state
  }
}

let rec loop = state =>
  if state.active && state.currentRoom != treasure {
    displayStatus(state)
    question(input, asString(get(messages, "prompt")), line => loop(process(state, line)))
  }

let rooms = objectEntries(get(data, "rooms"))->Js.Array2.reduce((map, (name, value)) => {
  let exits =
    objectEntries(get(value, "exits"))->Js.Array2.map(((direction, target)) => (
      direction,
      asString(target),
    ))
  let room = {
    description: asString(get(value, "description")),
    exits,
    items: get(value, "items")->asArray->Js.Array2.map(asString),
  }
  Belt.Map.String.set(map, name, room)
}, Belt.Map.String.empty)

say("welcome", "")
say("goal", "")
loop({currentRoom: start, rooms, inventory: [], active: true})
