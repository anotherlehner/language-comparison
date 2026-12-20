world := File with("data.json") contents parseJson
game := Map clone
game atPut("rooms", world at("rooms"))
game atPut("messages", world at("messages"))
game atPut("current", world at("start"))
game atPut("treasure", world at("treasure_room"))
game atPut("inventory", list())
game atPut("active", true)
game atPut("exit_order", Map clone)
game at("exit_order") atPut("Entrance Hall", list("north"))
game at("exit_order") atPut("Jungle Path", list("south", "east"))
game at("exit_order") atPut("River Bank", list("west"))
game at("exit_order") atPut("Storage Room", list("west"))
game at("exit_order") atPut("Treasure Chamber", list())

say := method(game, key, value,
	message := game at("messages") at(key) asMutable
	if(value isNil, value = "")
	message replaceSeq("{}", value asString) println
)

say_list := method(game, key, values,
	if(values size > 0, say(game, key, values join(", ")))
)

current_room := method(game,
	game at("rooms") at(game at("current"))
)

display_status := method(game,
	room := current_room(game)
	"--------------------------------------------------" println
	say(game, "location", game at("current"))
	room at("description") println
	say_list(game, "exits", game at("exit_order") at(game at("current")))
	say_list(game, "items", room at("items"))
	"--------------------------------------------------" println
)

has_item := method(items, name,
	items detect(item, item == name) != nil
)

enter_room := method(game, destination,
	game atPut("current", destination)
	if(destination == game at("treasure"),
		say(game, "game_over")
		say(game, "win")
		game atPut("active", false)
	)
)

chest_openable := method(game, exits,
	game at("current") == "Storage Room" and
	has_item(game at("inventory"), "Machete") and
	has_item(game at("inventory"), "Old Key") and
	exits at("Treasure Chamber") isNil
)

move_player := method(game, direction,
	room := current_room(game)
	exits := room at("exits")
	if(game at("current") == "Entrance Hall" and direction == "east",
		if(has_item(game at("inventory"), "Old Key"),
			say(game, "door_opens")
			exits atPut("east", "Storage Room")
			game at("exit_order") at("Entrance Hall") append("east")
			game atPut("current", "Storage Room")
		,
			say(game, "door_sealed")
		)
	,
		if(chest_openable(game, exits),
			say(game, "chest_opens")
			exits atPut("east", "Treasure Chamber")
			game at("exit_order") at("Storage Room") append("east")
			if(direction == "east",
				enter_room(game, "Treasure Chamber")
			,
				say(game, "path_open")
			)
		,
			destination := exits at(direction)
			if(destination,
				enter_room(game, destination)
			,
				say(game, "cannot_go", direction)
			)
		)
	)
)

title_case := method(text,
	text splitNoEmpties map(word, word asCapitalized) join(" ")
)

transfer_item := method(game, name, taking,
	room_items := current_room(game) at("items")
	source := if(taking, room_items, game at("inventory"))
	destination := if(taking, game at("inventory"), room_items)
	item := source detect(candidate, candidate asLowercase == name)
	if(item isNil,
		say(game, if(taking, "no_item", "not_carrying"), title_case(name))
		return
	)
	source remove(item)
	destination append(item)
	say(game, if(taking, "picked_up", "dropped"), item)
)

show_inventory := method(game,
	inventory := game at("inventory")
	if(inventory size == 0,
		say(game, "inventory_empty")
	,
		say_list(game, "inventory", inventory)
	)
)

process_command := method(game, input,
	words := input asLowercase splitNoEmpties
	if(words size == 0, return)
	action := words first

	if(action == "quit" or action == "exit",
		say(game, "quit")
		game atPut("active", false)
		return
	)
	if(action == "go",
		if(words size > 1, move_player(game, words at(1)), say(game, "go_where"))
		return
	)
	if(action == "get" or action == "take" or action == "drop",
		taking := action != "drop"
		if(words size > 1,
			transfer_item(game, words slice(1) join(" "), taking)
		,
			say(game, if(taking, "get_what", "drop_what"))
		)
		return
	)
	if(action == "look",
		display_status(game)
		return
	)
	if(action == "inventory" or action == "i",
		show_inventory(game)
		return
	)
	if(action == "help",
		say(game, "help")
		return
	)
	say(game, "unknown", input)
)

say(game, "welcome")
say(game, "goal")
while(game at("active") and game at("current") != game at("treasure"),
	display_status(game)
	File standardOutput write(game at("messages") at("prompt")) flush
	input := File standardInput readLine
	if(input isNil,
		game atPut("active", false)
	,
		process_command(game, input strip)
	)
)
