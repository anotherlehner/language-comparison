using StringTools;
import haxe.DynamicAccess;

typedef Room = {
  description:String, 
  exits:DynamicAccess<String>, 
  items:Array<String>};

class Adventure {
  static final Rule = "".rpad("-", 50);
  static final Dirs = ["north", "south", "east", "west"];

  var rooms:Map<String, Room> = [];
  var msgs:Map<String, String> = [];
  var inventory:Array<String> = [];
  var treasure:String;
  var current:String;
  var active = true;

  public function new() {
    var d:Dynamic = haxe.Json.parse(sys.io.File.getContent("data.json"));
    rooms = [for (k => v in (d.rooms : DynamicAccess<Room>)) k => v];
    msgs = [for (k => v in (d.messages : DynamicAccess<String>)) k => v];
    treasure = d.treasure_room;
    current = d.start;
  }

  function say(k:String, v = "") Sys.println(msgs[k].replace("{}", v));
  function sayList(k:String, vs:Array<String>) if (vs.length > 0) say(k, vs.join(", "));
  function hasAll(items:Array<String>) return Lambda.foreach(items, i -> inventory.contains(i));
  function titleCase(raw:String)
    return [for (w in raw.toLowerCase().split(" ")) if (w.length > 0) w.charAt(0).toUpperCase() + w.substr(1)].join(" ");


  function status() {
    var here = rooms[current];
    Sys.println(Rule);
    say("location", current);
    Sys.println(here.description);
    sayList("exits", [for (d in Dirs) if (here.exits.exists(d)) d]);
    sayList("items", here.items);
    Sys.println(Rule);
  }

  function enter(dest:String) {
    current = dest;
    if (dest == treasure) { say("game_over"); say("win"); active = false; }
  }

function move(dir:String) {
  var exits = rooms[current].exits;

  switch ([current, dir]) {
    case ["Entrance Hall", "east"] if (!hasAll(["Old Key"])):
      say("door_sealed");

    case ["Entrance Hall", "east"]:
      say("door_opens");
      exits.set("east", "Storage Room");
      enter("Storage Room");

    case ["Storage Room", _] if (hasAll(["Machete", "Old Key"]) && !exits.exists("east")):
      say("chest_opens");
      exits.set("east", "Treasure Chamber");
      if (dir == "east") enter("Treasure Chamber") else say("path_open");

    case [_, d] if (exits.exists(d)):
      enter(exits.get(d));

    case [_, d]:
      say("cannot_go", d);
  }
}

  function transfer(raw:String, taking:Bool) {
    var name = titleCase(raw);
    var src = taking ? rooms[current].items : inventory;
    var dst = taking ? inventory : rooms[current].items;
    if (!src.remove(name)) { say(taking ? "no_item" : "not_carrying", name); return; }
    dst.push(name);
    say(taking ? "picked_up" : "dropped", name);
  }

  function process(cmd:String) {
    var words = [for (w in cmd.toLowerCase().split(" ")) if (w.length > 0) w];
    if (words.length == 0) return;
    var arg = words.slice(1).join(" ");
    switch [words[0], arg] {
      case ["quit" | "exit", _]: say("quit"); active = false;
      case ["go", dir]: move(dir);
      case ["get" | "take", item]: transfer(item, true);
      case ["drop", item]: transfer(item, false);
      case ["look", _]: status();
      case ["inventory" | "i", _]: inventory.length == 0 ? say("inventory_empty") : sayList("inventory", inventory);
      case ["help", _]: say("help");
      default: say("unknown", cmd);
    }
  }

  public function run() {
    say("welcome"); say("goal");
    while (active) {
      status();
      Sys.print(msgs["prompt"]);
      try process(Sys.stdin().readLine().trim()) catch (_:haxe.io.Eof) break;
    }
  }

  static function main() new Adventure().run();
}