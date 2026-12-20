import gleam/dict
import gleam/dynamic.{type Dynamic}
import gleam/dynamic/decode
import gleam/io
import gleam/json
import gleam/list
import gleam/string

pub type Json {
  Object(List(#(String, Json)))
  Array(List(Json))
  Text(String)
}

@external(erlang, "file", "read_file")
fn read_file(name: String) -> Result(String, Dynamic)

@external(erlang, "adventure_order", "get_line")
fn get_line(prompt: String) -> Result(String, Nil)

fn json_decoder() -> decode.Decoder(Json) {
  let inner = decode.recursive(json_decoder)
  decode.one_of(decode.map(decode.string, Text), [
    decode.map(decode.list(inner), Array),
    decode.map(decode.dict(decode.string, inner), fn(entries) {
      Object(dict.to_list(entries))
    }),
  ])
}

@external(erlang, "adventure_order", "exit_order")
fn exit_order(source: String) -> List(#(String, List(String)))

fn order_exits(data: Json, order: List(#(String, List(String)))) -> Json {
  let rooms = field(data, "rooms")
  let rooms =
    list.fold(order, rooms, fn(rooms, entry) {
      let room = field(rooms, entry.0)
      let exits = field(room, "exits")
      let ordered =
        Object(list.map(entry.1, fn(key) { #(key, field(exits, key)) }))
      set(rooms, entry.0, set(room, "exits", ordered))
    })
  set(data, "rooms", rooms)
}

fn pairs(value: Json) -> List(#(String, Json)) {
  let assert Object(entries) = value
  entries
}

fn values(value: Json) -> List(Json) {
  let assert Array(entries) = value
  entries
}

fn text(value: Json) -> String {
  let assert Text(value) = value
  value
}

fn get(entries: List(#(String, Json)), key: String) -> Json {
  let assert Ok(#(_, value)) = list.find(entries, fn(entry) { entry.0 == key })
  value
}

fn put(
  entries: List(#(String, Json)),
  key: String,
  value: Json,
) -> List(#(String, Json)) {
  case entries {
    [] -> [#(key, value)]
    [#(k, _), ..rest] if k == key -> [#(key, value), ..rest]
    [entry, ..rest] -> [entry, ..put(rest, key, value)]
  }
}

fn field(value: Json, key: String) -> Json {
  get(pairs(value), key)
}

fn set(value: Json, key: String, child: Json) -> Json {
  Object(put(pairs(value), key, child))
}

fn strings(value: Json) -> List(String) {
  list.map(values(value), text)
}

fn string_array(items: List(String)) -> Json {
  Array(list.map(items, Text))
}

fn remove_first(items: List(String), item: String) -> List(String) {
  case items {
    [] -> []
    [first, ..rest] if first == item -> rest
    [first, ..rest] -> [first, ..remove_first(rest, item)]
  }
}

fn title_chars(chars: List(String), previous: Bool) -> String {
  case chars {
    [] -> ""
    [c, ..rest] -> {
      let cased = string.lowercase(c) != string.uppercase(c)
      let character = case previous {
        True -> string.lowercase(c)
        False -> string.uppercase(c)
      }
      character <> title_chars(rest, cased)
    }
  }
}

fn words(
  chars: List(String),
  current: String,
  output: List(String),
) -> List(String) {
  case chars {
    [] ->
      list.reverse(case current {
        "" -> output
        _ -> [current, ..output]
      })
    [c, ..rest] ->
      case c {
        " " | "\t" | "\n" | "\r" | "\f" ->
          words(rest, "", case current {
            "" -> output
            _ -> [current, ..output]
          })
        _ -> words(rest, current <> c, output)
      }
  }
}

type Game {
  Game(
    rooms: Json,
    messages: Json,
    current: String,
    treasure: String,
    inventory: List(String),
    active: Bool,
  )
}

fn say(game: Game, key: String, value: String) -> Nil {
  io.println(string.replace(text(field(game.messages, key)), "{}", value))
}

fn say_list(game: Game, key: String, items: List(String)) -> Nil {
  case items {
    [] -> Nil
    _ -> say(game, key, string.join(items, ", "))
  }
}

fn room(game: Game) -> Json {
  field(game.rooms, game.current)
}

fn update_room(game: Game, room: Json) -> Game {
  Game(..game, rooms: set(game.rooms, game.current, room))
}

fn status(game: Game) -> Nil {
  let room = room(game)
  let exits = pairs(field(room, "exits"))
  let items = strings(field(room, "items"))
  io.println(string.repeat("-", 50))
  say(game, "location", game.current)
  io.println(text(field(room, "description")))
  say_list(game, "exits", list.map(exits, fn(exit) { exit.0 }))
  say_list(game, "items", items)
  io.println(string.repeat("-", 50))
}

fn enter(game: Game, destination: String) -> Game {
  let game = Game(..game, current: destination)
  case destination == game.treasure {
    True -> {
      say(game, "game_over", "")
      say(game, "win", "")
      Game(..game, active: False)
    }
    False -> game
  }
}

fn move(game: Game, direction: String) -> Game {
  let room = room(game)
  let exits = field(room, "exits")
  let ready = has_item(game, "Machete") && has_item(game, "Old Key")
  case game.current, direction {
    "Entrance Hall", "east" ->
      case has_item(game, "Old Key") {
        True -> {
          say(game, "door_opens", "")
          let room =
            set(room, "exits", set(exits, "east", Text("Storage Room")))
          let game = update_room(game, room)
          Game(..game, current: "Storage Room")
        }
        False -> {
          say(game, "door_sealed", "")
          game
        }
      }
    "Storage Room", _ if ready -> {
      case has_exit(exits, "Treasure Chamber") {
        True -> normal_move(game, exits, direction)
        False -> {
          say(game, "chest_opens", "")
          let game =
            update_room(
              game,
              set(room, "exits", set(exits, "east", Text("Treasure Chamber"))),
            )
          case direction {
            "east" -> enter(game, "Treasure Chamber")
            _ -> {
              say(game, "path_open", "")
              game
            }
          }
        }
      }
    }
    _, _ -> normal_move(game, exits, direction)
  }
}

fn has_item(game: Game, name: String) -> Bool {
  list.contains(game.inventory, name)
}

fn has_exit(exits: Json, destination: String) -> Bool {
  list.any(pairs(exits), fn(exit) { exit.0 == destination })
}

fn normal_move(game: Game, exits: Json, direction: String) -> Game {
  case list.find(pairs(exits), fn(pair) { pair.0 == direction }) {
    Ok(#(_, destination)) -> enter(game, text(destination))
    Error(_) -> {
      say(game, "cannot_go", direction)
      game
    }
  }
}

fn item(game: Game, name: String, taking: Bool) -> Game {
  let name = title_chars(string.to_graphemes(name), False)
  let room = room(game)
  let items = strings(field(room, "items"))
  let source = case taking {
    True -> items
    False -> game.inventory
  }
  case list.contains(source, name), taking {
    False, True -> {
      say(game, "no_item", name)
      game
    }
    False, False -> {
      say(game, "not_carrying", name)
      game
    }
    True, True -> {
      transfer_item(game, room, items, name, True)
    }
    True, False -> {
      transfer_item(game, room, items, name, False)
    }
  }
}

fn transfer_item(
  game: Game,
  room: Json,
  items: List(String),
  name: String,
  taking: Bool,
) -> Game {
  let message = case taking {
    True -> "picked_up"
    False -> "dropped"
  }
  say(game, message, name)
  let room_items = case taking {
    True -> remove_first(items, name)
    False -> list.append(items, [name])
  }
  let inventory = case taking {
    True -> list.append(game.inventory, [name])
    False -> remove_first(game.inventory, name)
  }
  let game = update_room(game, set(room, "items", string_array(room_items)))
  Game(..game, inventory: inventory)
}

fn process(game: Game, input: String) -> Game {
  case words(string.to_graphemes(string.lowercase(input)), "", []) {
    [] -> game
    [action, ..args] ->
      case action, args {
        "quit", _ | "exit", _ -> {
          say(game, "quit", "")
          Game(..game, active: False)
        }
        "go", [] -> {
          say(game, "go_where", "")
          game
        }
        "go", [direction, ..] -> move(game, direction)
        "get", [] | "take", [] -> {
          say(game, "get_what", "")
          game
        }
        "get", _ | "take", _ -> item(game, string.join(args, " "), True)
        "drop", [] -> {
          say(game, "drop_what", "")
          game
        }
        "drop", _ -> item(game, string.join(args, " "), False)
        "look", _ -> {
          status(game)
          game
        }
        "inventory", _ | "i", _ -> {
          case game.inventory {
            [] -> say(game, "inventory_empty", "")
            items -> say_list(game, "inventory", items)
          }
          game
        }
        "help", _ -> {
          say(game, "help", "")
          game
        }
        _, _ -> {
          say(game, "unknown", input)
          game
        }
      }
  }
}

fn loop(game: Game) -> Nil {
  case game.active && game.current != game.treasure {
    False -> Nil
    True -> {
      status(game)
      let line = get_line(text(field(game.messages, "prompt")))
      case line {
        Error(_) -> Nil
        Ok(input) -> loop(process(game, string.trim(input)))
      }
    }
  }
}

pub fn main() -> Nil {
  let assert Ok(source) = read_file("data.json")
  let assert Ok(data) = json.parse(source, json_decoder())
  let data = order_exits(data, exit_order(source))
  let game =
    Game(
      field(data, "rooms"),
      field(data, "messages"),
      text(field(data, "start")),
      text(field(data, "treasure_room")),
      [],
      True,
    )
  say(game, "welcome", "")
  say(game, "goal", "")
  loop(game)
}
