local record Room
  description: string
  exits: {string: string}
  items: {string}
end

local record Data
  rooms: {string: Room}
  messages: {string: string}
  start: string
  treasure_room: string
end

local record Game
  rooms: {string: Room}
  messages: {string: string}
  current: string
  inventory: {string}
  treasure_room: string
  exit_order: {any: {string}}
  active: boolean
end

local lua_version = _VERSION:match("%d+%.%d+")
package.path = "lib/lua/share/lua/" .. lua_version .. "/?.lua;" .. package.path
package.cpath = "lib/lua/lib/lua/" .. lua_version .. "/?.so;" .. package.cpath
local cjson = require("cjson")

local function ordered_directions(exits: {string: string}): {string}
  local directions: {string} = {}
  for _, direction in ipairs({"north", "south", "east", "west"}) do
    if exits[direction] then
      table.insert(directions, direction)
    end
  end
  return directions
end

local function load_game(path: string): Game
  local file = assert(io.open(path))
  local data = cjson.decode(file:read("*a")) as Data
  file:close()

  local exit_order: {any: {string}} = {}
  for _, room in pairs(data.rooms) do
    exit_order[room.exits] = ordered_directions(room.exits)
  end

  return {
    rooms = data.rooms,
    messages = data.messages,
    current = data.start,
    inventory = {},
    treasure_room = data.treasure_room,
    exit_order = exit_order,
    active = true,
  }
end

local function say(game: Game, key: string, value: string)
  print((game.messages[key]:gsub("{}", function(): string
    return value
  end)))
end

local function say_list(game: Game, key: string, values: {string})
  if #values > 0 then
    say(game, key, table.concat(values, ", "))
  end
end

local function current_room(game: Game): Room
  return game.rooms[game.current]
end

local function display_status(game: Game)
  local room = current_room(game)
  print(("-"):rep(50))
  say(game, "location", game.current)
  print(room.description)
  say_list(game, "exits", game.exit_order[room.exits])
  say_list(game, "items", room.items)
  print(("-"):rep(50))
end

local function find(items: {string}, name: string): integer | nil
  for index, item in ipairs(items) do
    if item == name then
      return index
    end
  end
end

local function has_item(game: Game, name: string): boolean
  return find(game.inventory, name) ~= nil
end

local function enter_room(game: Game, destination: string)
  game.current = destination
  if game.current == game.treasure_room then
    say(game, "game_over", "")
    say(game, "win", "")
    game.active = false
  end
end

local function move_player(game: Game, direction: string)
  local exits = current_room(game).exits
  if game.current == "Entrance Hall" and direction == "east" then
    if has_item(game, "Old Key") then
      say(game, "door_opens", "")
      if not exits.east then
        table.insert(game.exit_order[exits], "east")
      end
      exits.east = "Storage Room"
      enter_room(game, "Storage Room")
    else
      say(game, "door_sealed", "")
    end
  elseif game.current == "Storage Room"
    and has_item(game, "Machete")
    and has_item(game, "Old Key")
    and not exits["Treasure Chamber"]
  then
    say(game, "chest_opens", "")
    if not exits.east then
      table.insert(game.exit_order[exits], "east")
    end
    exits.east = "Treasure Chamber"
    if direction == "east" then
      enter_room(game, "Treasure Chamber")
    else
      say(game, "path_open", "")
    end
  elseif exits[direction] then
    enter_room(game, exits[direction])
  else
    say(game, "cannot_go", direction)
  end
end

local function title(text: string): string
  return (text:gsub("(%a)([%a]*)", function(first: string, rest: string): string
    return first:upper() .. rest:lower()
  end))
end

local function transfer_item(game: Game, raw_name: string, taking: boolean)
  local name = title(raw_name)
  local room_items = current_room(game).items
  local source: {string}
  local destination: {string}
  if taking then
    source, destination = room_items, game.inventory
  else
    source, destination = game.inventory, room_items
  end

  local index = find(source, name)
  if not index then
    say(game, taking and "no_item" or "not_carrying", name)
    return
  end

  table.insert(destination, table.remove(source, index))
  say(game, taking and "picked_up" or "dropped", name)
end

local function handle_item_command(game: Game, action: string, words: {string})
  local taking = action ~= "drop"
  if not words[2] then
    say(game, taking and "get_what" or "drop_what", "")
    return
  end

  transfer_item(game, table.concat(words, " ", 2), taking)
end

local function show_inventory(game: Game)
  say_list(game, "inventory", game.inventory)
  if #game.inventory == 0 then
    say(game, "inventory_empty", "")
  end
end

local function process_command(game: Game, input: string)
  local words: {string} = {}
  for word in input:lower():gmatch("%S+") do
    table.insert(words, word)
  end

  local action = words[1]
  if action == "quit" or action == "exit" then
    say(game, "quit", "")
    game.active = false
  elseif action == "go" then
    if words[2] then
      move_player(game, words[2])
    else
      say(game, "go_where", "")
    end
  elseif action == "get" or action == "take" or action == "drop" then
    handle_item_command(game, action, words)
  elseif action == "look" then
    display_status(game)
  elseif action == "inventory" or action == "i" then
    show_inventory(game)
  elseif action == "help" then
    say(game, "help", "")
  elseif action then
    say(game, "unknown", input)
  end
end

local function run_game(game: Game)
  say(game, "welcome", "")
  say(game, "goal", "")
  while game.active and game.current ~= game.treasure_room do
    display_status(game)
    io.write(game.messages.prompt)
    io.flush()
    local input = io.read("*l")
    if not input then
      game.active = false
    else
      process_command(game, input:match("^%s*(.-)%s*$"))
    end
  end
end

run_game(load_game("data.json"))
