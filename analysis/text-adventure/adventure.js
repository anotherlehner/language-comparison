const { readFileSync } = require("node:fs");
const { createInterface } = require("node:readline");

const world = JSON.parse(readFileSync("data.json", "utf8"));
const game = { current: world.start, inventory: [], active: true };

const has = (...items) => items.every((item) => game.inventory.includes(item));
const say = (key, value = "") => console.log(world.messages[key].replaceAll("{}", value));
const sayList = (key, list) => list.length && say(key, list.join(", "));
const room = () => world.rooms[game.current];

const enterRoom = (dest) => {
  game.current = dest;
  if (dest === world.treasure_room) {
    say("game_over");
    say("win");
    game.active = false;
  }
};

const showStatus = () => {
  const { description, exits, items } = room();
  console.log("-".repeat(50));
  say("location", game.current);
  console.log(description);
  sayList("exits", Object.keys(exits));
  sayList("items", items);
  console.log("-".repeat(50));
};

const move = (dir) => {
  const { exits } = room();
  if (game.current === "Entrance Hall" && dir === "east") {
    return has("Old Key")
      ? (say("door_opens"), (exits.east = "Storage Room"), (game.current = "Storage Room"))
      : say("door_sealed");
  }
  if (game.current === "Storage Room" 
      && has("Machete", "Old Key") 
      && !Object.hasOwn(exits, "Treasure Chamber")) {
    say("chest_opens");
    exits.east = "Treasure Chamber";
    return dir === "east" ? enterRoom("Treasure Chamber") : say("path_open");
  }
  if (Object.hasOwn(exits, dir)) enterRoom(exits[dir]);
  else say("cannot_go", dir);
};

const transfer = (name, taking) => {
  const from = taking ? room().items : game.inventory;
  const to = taking ? game.inventory : room().items;
  const i = from.indexOf(name);
  if (i < 0) return say(taking ? "no_item" : "not_carrying", name);
  to.push(...from.splice(i, 1));
  say(taking ? "picked_up" : "dropped", name);
};

const titleCase = (str) => str.replace(/\b\p{L}/gu, (ch) => ch.toUpperCase());

const runCommand = (raw) => {
  const [verb, ...args] = raw.toLowerCase().split(/\s+/u);
  const arg = args.join(" ");
  if (verb === "quit" || verb === "exit") return say("quit"), void (game.active = false);
  if (verb === "go") return args[0] ? move(args[0]) : say("go_where");
  if (verb === "get" || verb === "take" || verb === "drop") {
    const taking = verb !== "drop";
    return arg ? transfer(titleCase(arg), taking) : say(taking ? "get_what" : "drop_what");
  }
  if (verb === "look") return showStatus();
  if (verb === "inventory" || verb === "i")
    return game.inventory.length ? sayList("inventory", game.inventory) : say("inventory_empty");
  if (verb === "help") return say("help");
  say("unknown", raw);
};

const prompt = () => {
  showStatus();
  process.stdout.write(world.messages.prompt);
};

(async () => {
  say("welcome");
  say("goal");
  if (!game.active || game.current === world.treasure_room) return;
  prompt();
  for await (const line of createInterface({ input: process.stdin, crlfDelay: Infinity })) {
    const cmd = line.trim();
    if (cmd) runCommand(cmd);
    if (!game.active || game.current === world.treasure_room) break;
    prompt();
  }
})();