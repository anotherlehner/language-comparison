app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Path
import pf.Stdin
import pf.Stdout

Room : {
	description : Str,
	exits : Dict(Str, Str),
	items : List(Str),
}

World : {
	start : Str,
	treasure_room : Str,
	rooms : Dict(Str, Room),
	messages : Dict(Str, Str),
}

Game : {
	world : World,
	current : Str,
	inventory : List(Str),
	active : Bool,
}

lookup = |dict, key, error| {
	match Dict.get(dict, key) {
		Ok(text) => text
		Err(_) => crash error
	}
}

message = |world, key| lookup(world.messages, key, "Missing message in data.json")

room_for = |game| lookup(game.world.rooms, game.current, "Current room is missing from data.json")

has_exit = |room, direction| Dict.contains(room.exits, direction)

replace_placeholder = |template, value| {
	match Str.split_first(template, "{}") {
		Ok(parts) => Str.concat(Str.concat(parts.before, value), parts.after)
		Err(_) => template
	}
}

say! = |world, key, value| {
	Stdout.line!(replace_placeholder(message(world, key), value))
}

say_list! = |world, key, items| if (items == []) Stdout.write!("") else say!(world, key, Str.join_with(items, ", "))

ordered_exits = |room| {
	List.keep_if(
		["north", "south", "east", "west"],
		|direction| has_exit(room, direction),
	)
}

show_status! = |game| {
	room = room_for(game)
	Stdout.line!("--------------------------------------------------")?
	say!(game.world, "location", game.current)?
	Stdout.line!(room.description)?
	say_list!(game.world, "exits", ordered_exits(room))?
	say_list!(game.world, "items", room.items)?
	Stdout.line!("--------------------------------------------------")
}

enter_room! = |game, destination| {
	updated = { ..game, current: destination }
	if destination == game.world.treasure_room {
		say!(game.world, "game_over", "")?
		say!(game.world, "win", "")?
		Ok({ ..updated, active: False })
	} else Ok(updated)
}

with_exit = |game, room_name, direction, destination| {
	room = lookup(game.world.rooms, room_name, "Room is missing from data.json")
	updated_room = { ..room, exits: Dict.insert(room.exits, direction, destination) }
	updated_rooms = Dict.insert(game.world.rooms, room_name, updated_room)
	{ ..game, world: { ..game.world, rooms: updated_rooms } }
}

move_player! = |game, direction| {
	room = room_for(game)
	has_key = List.contains(game.inventory, "Old Key")
	has_machete = List.contains(game.inventory, "Machete")
	at_sealed_door = game.current == "Entrance Hall" and direction == "east"
	can_open_chest =
		game.current == "Storage Room"
			and has_key
			and has_machete
			and has_exit(room, "east") == False

	if at_sealed_door {
		if has_key {
			say!(game.world, "door_opens", "")?
			opened = with_exit(game, game.current, "east", "Storage Room")
			enter_room!(opened, "Storage Room")
		} else {
			say!(game.world, "door_sealed", "")?
			Ok(game)
		}
	} else if can_open_chest {
		say!(game.world, "chest_opens", "")?
		opened = with_exit(game, game.current, "east", "Treasure Chamber")
		if (direction == "east") enter_room!(opened, "Treasure Chamber") else {
			say!(game.world, "path_open", "")?
			Ok(opened)
		}
	} else match Dict.get(room.exits, direction) {
		Ok(destination) => enter_room!(game, destination)
		Err(_) => {
			say!(game.world, "cannot_go", direction)?
			Ok(game)
		}
	}
}

transfer_item! = |game, item, taking| {
	room = room_for(game)
	source = if (taking) room.items else game.inventory
	success_message = if (taking) "picked_up" else "dropped"
	failure_message = if (taking) "no_item" else "not_carrying"

	if List.contains(source, item) {
		updated_room =
			if (taking) { ..room, items: List.keep_if(room.items, |name| name != item) }
			else { ..room, items: List.append(room.items, item) }
		updated_inventory = if (taking) List.append(game.inventory, item) else List.keep_if(game.inventory, |name| name != item)
		updated_rooms = Dict.insert(game.world.rooms, game.current, updated_room)
		updated_world = { ..game.world, rooms: updated_rooms }
		updated_game = { ..game, world: updated_world, inventory: updated_inventory }
		say!(game.world, success_message, item)?
		Ok(updated_game)
	} else {
		say!(game.world, failure_message, item)?
		Ok(game)
	}
}

upper_first_ascii = |text| {
	match Str.to_utf8(text) {
		[] => text
		[first, .. as rest] => {
			upper = if (first >= 97 and first <= 122) first - 32 else first
			match Str.from_utf8(List.concat([upper], rest)) {
				Ok(value) => value
				Err(_) => crash "Invalid UTF-8"
			}
		}
	}
}

title_case = |text| {
	Str.split_on(Str.with_ascii_lowercased(text), " ")
		|> List.keep_if(|word| word != "")
		|> List.map(upper_first_ascii)
		|> Str.join_with(" ")
}

item_command! = |game, items, taking| {
	if items == [] {
		key = if (taking) "get_what" else "drop_what"
		say!(game.world, key, "")?
		Ok(game)
	} else transfer_item!(game, title_case(Str.join_with(items, " ")), taking)
}

show_inventory! = |game| if (game.inventory == []) say!(game.world, "inventory_empty", "") else say_list!(game.world, "inventory", game.inventory)

continue_with! = |game, output| {
	output?
	Ok(game)
}

quit_game! = |game| {
	say!(game.world, "quit", "")?
	Ok({ ..game, active: False })
}

process_command! = |game, input| {
	line = Str.trim(input)
	words =
		Str.split_on(Str.with_ascii_lowercased(line), " ")
			|> List.keep_if(|word| word != "")

	match words {
		[] => Ok(game)
		[command, .. as args] => match command {
			"quit" | "exit" => quit_game!(game)
			"go" => match args {
				[] => continue_with!(game, say!(game.world, "go_where", ""))
				[direction, .. as _rest] => move_player!(game, direction)
			}
			"get" | "take" => item_command!(game, args, True)
			"drop" => item_command!(game, args, False)
			"look" => continue_with!(game, show_status!(game))
			"inventory" | "i" => continue_with!(game, show_inventory!(game))
			"help" => continue_with!(game, say!(game.world, "help", ""))
			_ => continue_with!(game, say!(game.world, "unknown", line))
		}
	}
}

game_loop! = |game| {
	if game.active {
		show_status!(game)?
		Stdout.write!(message(game.world, "prompt"))?
		match Stdin.line!() {
			Ok(line) => game_loop!(process_command!(game, line)?)
			Err(EndOfInput) => Ok({})
			Err(error) => Err(error)
		}
	} else Ok({})
}

main! = |_args| {
	data = Path.read_utf8!(Path.utf8("data.json"))?
	world : World
	world = Json.parse(data)?
	Stdout.line!(message(world, "welcome"))?
	Stdout.line!(message(world, "goal"))?
	game_loop!({
		world,
		current: world.start,
		inventory: [],
		active: True,
	})
}
