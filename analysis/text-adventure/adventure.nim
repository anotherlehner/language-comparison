import std/[json, sequtils, strutils]

type Game = object
  rooms, messages: JsonNode
  current, treasure: string
  inventory: seq[string]
  active: bool

template room(g: Game): JsonNode = g.rooms[g.current]
proc say(g: Game, key, val = "") = echo g.messages[key].getStr.replace("{}", val)
proc sayList(g: Game, key: string, vals: seq[string]) =
  if vals.len > 0: g.say(key, vals.join(", "))

proc titleCase(s: string): string =
  s.splitWhitespace.mapIt(
    if it.len == 0: "" else: it[0].toUpperAscii & it[1 .. ^1].toLowerAscii
  ).join(" ")

proc enterRoom(g: var Game, dest: string) =
  g.current = dest
  if dest == g.treasure:
    for k in ["game_over", "win"]: g.say(k)
    g.active = false

proc displayStatus(g: Game) =
  let r = g.room
  echo '-'.repeat(50)
  g.say("location", g.current)
  echo r["description"].getStr
  g.sayList("exits", @["north", "south", "east", "west"].filterIt(r["exits"].hasKey(it)))
  g.sayList("items", r["items"].elems.mapIt(it.getStr))
  echo '-'.repeat(50)

proc movePlayer(g: var Game, dir: string) =
  var exits = g.room["exits"]
  let hasKey = "Old Key" in g.inventory
  if g.current == "Entrance Hall" and dir == "east":
    if hasKey:
      g.say("door_opens"); exits["east"] = %"Storage Room"; g.enterRoom("Storage Room")
    else: g.say("door_sealed")
  elif g.current == "Storage Room" and hasKey and "Machete" in g.inventory and
      not exits.hasKey("Treasure Chamber"):
    g.say("chest_opens"); exits["east"] = %"Treasure Chamber"
    if dir == "east": g.enterRoom("Treasure Chamber") else: g.say("path_open")
  elif exits.hasKey(dir): g.enterRoom(exits[dir].getStr)
  else: g.say("cannot_go", dir)

proc transferItem(g: var Game, rawName: string, taking: bool) =
  let name = rawName.titleCase
  var items = g.room["items"]
  if taking:
    let idx = items.elems.mapIt(it.getStr).find(name)
    if idx >= 0: items.elems.delete(idx); g.inventory.add(name); g.say("picked_up", name)
    else: g.say("no_item", name)
  else:
    let idx = g.inventory.find(name)
    if idx >= 0: g.inventory.delete(idx); items.add(%name); g.say("dropped", name)
    else: g.say("not_carrying", name)

proc processCommand(g: var Game, cmd: string) =
  let parts = cmd.toLowerAscii.strip.splitWhitespace(maxsplit = 1)
  if parts.len == 0: return
  let args = if parts.len > 1: parts[1].strip else: ""
  template reqArg(msgKey, body: untyped) =
    if args.len == 0: g.say(msgKey) else: body

  case parts[0]
  of "quit", "exit": g.say("quit"); g.active = false
  of "go": reqArg("go_where", g.movePlayer(args))
  of "get", "take": reqArg("get_what", g.transferItem(args, true))
  of "drop": reqArg("drop_what", g.transferItem(args, false))
  of "look": g.displayStatus()
  of "inventory", "i":
    if g.inventory.len == 0: g.say("inventory_empty") else: g.sayList("inventory", g.inventory)
  of "help": g.say("help")
  else: g.say("unknown", cmd)

proc main() =
  let d = parseFile("data.json")
  var g = Game(rooms: d["rooms"], messages: d["messages"], current: d["start"].getStr,
               treasure: d["treasure_room"].getStr, active: true)
  for k in ["welcome", "goal"]: g.say(k)
  var line: string
  while g.active:
    g.displayStatus()
    stdout.write(g.messages["prompt"].getStr); flushFile(stdout)
    if not readLine(stdin, line): break
    g.processCommand(line)

main()