{ readFileSync } = require "node:fs"
{ createInterface } = require "node:readline"

world = JSON.parse readFileSync "data.json", "utf8"
game = current: world.start, inventory: [], active: yes

has = (items...) -> items.every (item) -> item in game.inventory
say = (key, value = "") -> console.log world.messages[key].replaceAll "{}", value
sayList = (key, list) -> say key, list.join ", " if list.length
room = -> world.rooms[game.current]

enterRoom = (dest) ->
  game.current = dest
  if dest is world.treasure_room
    say "game_over"
    say "win"
    game.active = no

showStatus = ->
  { description, exits, items } = room()
  console.log "-".repeat 50
  say "location", game.current
  console.log description
  sayList "exits", Object.keys exits
  sayList "items", items
  console.log "-".repeat 50

move = (dir) ->
  { exits } = room()
  if game.current is "Entrance Hall" and dir is "east"
    return if has "Old Key" 
      then (say "door_opens"; exits.east = "Storage Room"; game.current = "Storage Room") 
      else say "door_sealed"
  if game.current is "Storage Room" and has("Machete", "Old Key") and not Object.hasOwn exits, "Treasure Chamber"
    say "chest_opens"
    exits.east = "Treasure Chamber"
    return if dir is "east" then enterRoom "Treasure Chamber" else say "path_open"
  if Object.hasOwn exits, dir then enterRoom exits[dir] else say "cannot_go", dir

transfer = (name, taking) ->
  from = if taking then room().items else game.inventory
  to = if taking then game.inventory else room().items
  i = from.indexOf name
  return say(if taking then "no_item" else "not_carrying", name) if i < 0
  to.push from.splice(i, 1)...
  say (if taking then "picked_up" else "dropped"), name

titleCase = (str) -> str.replace /\b\p{L}/gu, (ch) -> ch.toUpperCase()

runCommand = (raw) ->
  [verb, args...] = raw.toLowerCase().split /\s+/u
  arg = args.join " "
  return (say "quit"; game.active = no) if verb in ["quit", "exit"]
  return (if args[0] then move args[0] else say "go_where") if verb is "go"
  if verb in ["get", "take", "drop"]
    taking = verb isnt "drop"
    return if arg then transfer(titleCase(arg), taking) else say(if taking then "get_what" else "drop_what")
  return showStatus() if verb is "look"
  return (if game.inventory.length then sayList "inventory", game.inventory else say "inventory_empty") if verb in ["inventory", "i"]
  return say "help" if verb is "help"
  say "unknown", raw

prompt = ->
  showStatus()
  process.stdout.write world.messages.prompt

do ->
  say "welcome"
  say "goal"
  return if not game.active or game.current is world.treasure_room
  prompt()
  for await line from createInterface input: process.stdin, crlfDelay: Infinity
    cmd = line.trim()
    runCommand cmd if cmd
    break if not game.active or game.current is world.treasure_room
    prompt()