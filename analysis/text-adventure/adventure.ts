import { readFileSync } from "node:fs";
import { createInterface } from "node:readline";

type Room = { description: string; exits: Record<string, string>; items: string[] };
type World = { start: string; treasure_room: string; rooms: Record<string, Room>; messages: Record<string, string> };
type Game = { world: World; current: string; inventory: string[]; active: boolean };

const world = JSON.parse(readFileSync("data.json", "utf8")) as World;
const game: Game = { world, current: world.start, inventory: [], active: true };

const say = (key: string, value = "") => console.log(game.world.messages[key].replaceAll("{}", value));
const sayList = (key: string, values: string[]) => values.length && say(key, values.join(", "));
const room = () => game.world.rooms[game.current];
const has = (item: string) => game.inventory.includes(item);
const title = (s: string) => s.replace(/\p{L}[\p{L}\p{M}]*/gu, (w) => w[0].toUpperCase() + w.slice(1).toLowerCase());

const displayStatus = () => {
  console.log("-".repeat(50));
  say("location", game.current);
  console.log(room().description);
  sayList("exits", Object.keys(room().exits));
  sayList("items", room().items);
  console.log("-".repeat(50));
};

const enterRoom = (dest: string) => {
  game.current = dest;
  if (dest === game.world.treasure_room) {
    say("game_over");
    say("win");
    game.active = false;
  }
};

const movePlayer = (dir: string) => {
  const r = room();
  if (game.current === "Entrance Hall" && dir === "east") {
    if (!has("Old Key")) return say("door_sealed");
    say("door_opens");
    enterRoom((r.exits.east = "Storage Room"));
  } else if (game.current === "Storage Room" && has("Machete") && has("Old Key") && !Object.hasOwn(r.exits, "Treasure Chamber")) {
    say("chest_opens");
    r.exits.east = "Treasure Chamber";
    dir === "east" ? enterRoom("Treasure Chamber") : say("path_open");
  } else if (Object.hasOwn(r.exits, dir)) {
    enterRoom(r.exits[dir]);
  } else {
    say("cannot_go", dir);
  }
};

const handleItem = (taking: boolean, args: string[]) => {
  if (!args.length) return say(taking ? "get_what" : "drop_what");
  const name = title(args.join(" "));
  const src = taking ? room().items : game.inventory;
  const dst = taking ? game.inventory : room().items;
  const i = src.indexOf(name);
  if (i < 0) return say(taking ? "no_item" : "not_carrying", name);
  dst.push(...src.splice(i, 1));
  say(taking ? "picked_up" : "dropped", name);
};

const handleCommand = (raw: string) => {
  const [cmd, ...args] = raw.toLowerCase().split(/\s+/u);
  if (cmd === "quit" || cmd === "exit") return (game.active = false), say("quit");
  if (cmd === "look") return displayStatus();
  if (cmd === "inventory" || cmd === "i") return game.inventory.length ? sayList("inventory", game.inventory) : say("inventory_empty");
  if (cmd === "help") return say("help");
  if (cmd === "go") return args.length ? movePlayer(args[0]) : say("go_where");
  if (cmd === "get" || cmd === "take" || cmd === "drop") return handleItem(cmd !== "drop", args);
  say("unknown", raw);
};

const runGame = async () => {
  const rl = createInterface({ input: process.stdin, output: process.stdout, crlfDelay: Infinity });
  say("welcome");
  say("goal");
  try {
    for await (const line of rl) {
      if (!game.active || game.current === game.world.treasure_room) break;
      displayStatus();
      process.stdout.write(game.world.messages.prompt);
      const cmd = line.trim();
      if (cmd) handleCommand(cmd);
      if (!game.active || game.current === game.world.treasure_room) break;
    }
  } finally {
    rl.close();
  }
};

runGame().catch((err: unknown) => (console.error(err), (process.exitCode = 1)));