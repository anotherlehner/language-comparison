package main

import "core:encoding/json"
import "core:fmt"
import "core:os"
import "core:slice"
import "core:strings"

Room :: struct {
	description: string,
	exits:       map[string]string,
	items:       [dynamic]string,
}

Game :: struct {
	rooms:     map[string]Room,
	messages:  map[string]string,
	current:   string,
	treasure:  string,
	inventory: [dynamic]string,
	active:    bool,
}

GameData :: struct {
	rooms:         map[string]Room,
	messages:      map[string]string,
	start:         string,
	treasure_room: string,
}

say :: proc(g: Game, key: string, val := "") {
	msg, ok := g.messages[key]
	if !ok do return
	out, _ := strings.replace_all(msg, "{}", val)
	defer delete(out)
	fmt.println(out)
}

say_list :: proc(g: Game, key: string, vals: []string) {
	if len(vals) == 0 do return
	joined := strings.join(vals, ", ")
	defer delete(joined)
	say(g, key, joined)
}

enter_room :: proc(g: ^Game, dest: string) {
	g.current = dest
	if dest == g.treasure {
		say(g^, "game_over")
		say(g^, "win")
		g.active = false
	}
}

display_status :: proc(g: Game) {
	r, ok := g.rooms[g.current]
	if !ok do return

	fmt.println(strings.repeat("-", 50))
	say(g, "location", g.current)
	fmt.println(r.description)

	exits: [dynamic]string
	defer delete(exits)
	for dir in ([?]string{"north", "south", "east", "west"}) {
		if dir in r.exits do append(&exits, dir)
	}
	say_list(g, "exits", exits[:])
	say_list(g, "items", r.items[:])
	fmt.println(strings.repeat("-", 50))
}

move_player :: proc(g: ^Game, dir: string) {
	r, ok := &g.rooms[g.current]
	if !ok do return

	has_key := slice.contains(g.inventory[:], "Old Key")
	has_machete := slice.contains(g.inventory[:], "Machete")

	if g.current == "Entrance Hall" && dir == "east" {
		if has_key {
			say(g^, "door_opens")
			r.exits["east"] = "Storage Room"
			enter_room(g, "Storage Room")
		} else {
			say(g^, "door_sealed")
		}
	} else if g.current == "Storage Room" && has_machete && has_key && !("Treasure Chamber" in r.exits) {
		say(g^, "chest_opens")
		r.exits["east"] = "Treasure Chamber"
		if dir == "east" do enter_room(g, "Treasure Chamber")
		else do say(g^, "path_open")
	} else if dest, exists := r.exits[dir]; exists {
		enter_room(g, dest)
	} else {
		say(g^, "cannot_go", dir)
	}
}

title_words :: proc(raw: string) -> string {
	words := strings.fields(raw)
	defer delete(words)

	out: [dynamic]string
	defer delete(out)

	for w in words {
		if len(w) == 0 do continue
		lower := strings.to_lower(w)
		defer delete(lower)
		b := transmute([]byte)lower
		if len(b) > 0 && b[0] >= 'a' && b[0] <= 'z' do b[0] -= 'a' - 'A'
		append(&out, strings.clone(string(b)))
	}
	defer for s in out do delete(s)

	return strings.join(out[:], " ")
}

transfer_item :: proc(g: ^Game, raw: string, taking: bool) {
	name := title_words(raw)
	defer delete(name)

	r, ok := &g.rooms[g.current]
	if !ok do return

	list := &r.items if taking else &g.inventory
	idx := slice.linear_search(list^[:], name)
	if i, found := idx.?; found {
		item := list^[i]
		ordered_remove(list, i)
		append(&g.inventory if taking else &r.items, item)
		say(g^, "picked_up" if taking else "dropped", name)
	} else {
		say(g^, "no_item" if taking else "not_carrying", name)
	}
}

process_command :: proc(g: ^Game, cmd: string) {
	lower := strings.to_lower(cmd)
	defer delete(lower)
	trimmed := strings.trim_space(lower)
	if len(trimmed) == 0 do return

	space_idx := strings.index_any(trimmed, " \t\r\n")
	action := trimmed[:space_idx] if space_idx >= 0 else trimmed
	args := strings.trim_space(trimmed[space_idx:]) if space_idx >= 0 else ""

	switch action {
	case "quit", "exit":
		say(g^, "quit")
		g.active = false
	case "go":
		if len(args) == 0 do say(g^, "go_where") else do move_player(g, args)
	case "get", "take":
		if len(args) == 0 do say(g^, "get_what") else do transfer_item(g, args, true)
	case "drop":
		if len(args) == 0 do say(g^, "drop_what") else do transfer_item(g, args, false)
	case "look":
		display_status(g^)
	case "inventory", "i":
		if len(g.inventory) == 0 do say(g^, "inventory_empty")
		else do say_list(g, "inventory", g.inventory[:])
	case "help":
		say(g^, "help")
	case:
		say(g^, "unknown", strings.trim_space(cmd))
	}
}

main :: proc() {
	data, ok := os.read_entire_file("data.json")
	if !ok {
		fmt.eprintln("Failed to read data.json")
		os.exit(1)
	}
	defer delete(data)

	parsed: GameData
	if err := json.unmarshal(data, &parsed); err != nil {
		fmt.eprintfln("Failed to parse data.json: %v", err)
		os.exit(1)
	}

	g := Game{
		rooms     = parsed.rooms,
		messages  = parsed.messages,
		current   = parsed.start,
		treasure  = parsed.treasure_room,
		inventory = make([dynamic]string),
		active    = true,
	}

	say(g, "welcome")
	say(g, "goal")

	buf: [1024]byte
	for g.active {
		display_status(g)
		if prompt, has := g.messages["prompt"]; has do fmt.print(prompt)
		n, err := os.read(os.stdin, buf[:])
		if err != 0 || n <= 0 do break
		process_command(&g, string(buf[:n]))
	}
}