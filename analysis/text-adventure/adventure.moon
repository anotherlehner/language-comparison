lua_version = string.match _VERSION, "%d+%.%d+"
package.path = "lib/lua/share/lua/" .. lua_version .. "/?.lua;" .. package.path
package.cpath = "lib/lua/lib/lua/" .. lua_version .. "/?.so;" .. package.cpath

cjson = require "cjson"

file = assert io.open "data.json"
data = cjson.decode file\read "*a"
file\close!

game =
  rooms: data.rooms
  messages: data.messages
  treasure: data.treasure_room
  current: data.start
  inventory: {}
  active: true

say = (key, value = "") ->
  output = string.gsub game.messages[key], "{}", value
  print output

say_list = (key, values) ->
  say key, table.concat values, ", " if #values > 0

room = -> game.rooms[game.current]

has_item = (name) ->
  for item in *game.inventory
    return true if item == name
  false

enter = (destination) ->
  game.current = destination
  if destination == game.treasure
    say "game_over"
    say "win"
    game.active = false

status = ->
  here = room!
  print string.rep "-", 50
  say "location", game.current
  print here.description

  exits = {}
  for direction in *{"north", "south", "east", "west"}
    table.insert exits, direction if here.exits[direction]
  say_list "exits", exits
  say_list "items", here.items
  print string.rep "-", 50

move = (direction) ->
  here = room!
  exits = here.exits

  if game.current == "Entrance Hall" and direction == "east"
    if has_item "Old Key"
      say "door_opens"
      exits.east = "Storage Room"
      enter "Storage Room"
    else
      say "door_sealed"
  elseif game.current == "Storage Room" and
      has_item("Machete") and has_item("Old Key") and
      not exits["Treasure Chamber"]
    say "chest_opens"
    exits.east = "Treasure Chamber"
    if direction == "east"
      enter "Treasure Chamber"
    else
      say "path_open"
  elseif exits[direction]
    enter exits[direction]
  else
    say "cannot_go", direction

title_name = (name) ->
  string.gsub name, "(%a)([%a]*)", (first, rest) ->
    first\upper! .. rest\lower!

transfer = (name, taking) ->
  name = title_name name
  source = nil
  destination = nil
  if taking
    source = room().items
    destination = game.inventory
  else
    source = game.inventory
    destination = room().items

  index = nil
  for i, item in ipairs source
    if item == name
      index = i
      break

  if index
    table.insert destination, table.remove source, index
    key = if taking then "picked_up" else "dropped"
    say key, name
  else
    key = if taking then "no_item" else "not_carrying"
    say key, name

show_inventory = ->
  if #game.inventory == 0
    say "inventory_empty"
  else
    say_list "inventory", game.inventory

process = (command) ->
  words = {}
  for word in command\lower!\gmatch "%S+"
    table.insert words, word
  return if #words == 0

  action = words[1]
  args = table.concat words, " ", 2

  switch action
    when "quit", "exit"
      say "quit"
      game.active = false
    when "go"
      if args == "" then say "go_where" else move args
    when "get", "take"
      if args == "" then say "get_what" else transfer args, true
    when "drop"
      if args == "" then say "drop_what" else transfer args, false
    when "look"
      status!
    when "inventory", "i"
      show_inventory!
    when "help"
      say "help"
    else
      say "unknown", command

say "welcome"
say "goal"
while game.active
  status!
  io.write game.messages.prompt
  io.flush!
  input = io.read "*l"
  break unless input
  process input\match "^%s*(.-)%s*$"
