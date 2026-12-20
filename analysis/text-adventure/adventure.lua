local version = _VERSION:match("%d+%.%d+")
package.path = "lib/lua/share/lua/" .. version .. "/?.lua;" .. package.path
package.cpath = "lib/lua/lib/lua/" .. version .. "/?.so;" .. package.cpath

local cjson = require("cjson")

local function ordered_directions(exits)
	local directions = {}
	for _, direction in ipairs({ "north", "south", "east", "west" }) do
		if exits[direction] then
			table.insert(directions, direction)
		end
	end
	return directions
end

local function load_game(path)
	local file = assert(io.open(path or "data.json"))
	local data = cjson.decode(file:read("*a"))
	file:close()

	local exit_order = {}
	for _, room in pairs(data.rooms) do
		exit_order[room.exits] = ordered_directions(room.exits)
	end

	return {
		rooms = data.rooms,
		messages = data.messages,
		current = data.start,
		treasure = data.treasure_room,
		inventory = {},
		exit_order = exit_order,
		active = true,
	}
end

local function say(game, key, value)
	print((game.messages[key]:gsub("{}", function()
		return value or ""
	end)))
end

local function say_list(game, key, items)
	if #items > 0 then
		say(game, key, table.concat(items, ", "))
	end
end

local function current_room(game)
	return game.rooms[game.current]
end

local function status(game)
	local room = current_room(game)
	print(("-"):rep(50))
	say(game, "location", game.current)
	print(room.description)
	say_list(game, "exits", game.exit_order[room.exits])
	say_list(game, "items", room.items)
	print(("-"):rep(50))
end

local function find_item(items, name)
	for index, item in ipairs(items) do
		if item == name then
			return index
		end
	end
end

local function enter_room(game, destination)
	game.current = destination
	if game.current == game.treasure then
		say(game, "game_over")
		say(game, "win")
	end
end

local function move(game, direction)
	local exits = current_room(game).exits
	if game.current == "Entrance Hall" and direction == "east" then
		if find_item(game.inventory, "Old Key") then
			say(game, "door_opens")
			if not exits.east then
				table.insert(game.exit_order[exits], "east")
			end
			enter_room(game, "Storage Room")
		else
			say(game, "door_sealed")
		end
	elseif game.current == "Storage Room"
		and find_item(game.inventory, "Machete")
		and find_item(game.inventory, "Old Key")
		and not exits["Treasure Chamber"]
	then
		say(game, "chest_opens")
		if not exits.east then
			table.insert(game.exit_order[exits], "east")
		end
		exits.east = "Treasure Chamber"
		if direction == "east" then
			enter_room(game, "Treasure Chamber")
		else
			say(game, "path_open")
		end
	elseif exits[direction] then
		enter_room(game, exits[direction])
	else
		say(game, "cannot_go", direction)
	end
end

local function transfer_item(game, name, taking)
	local room_items = current_room(game).items
	local source, destination = room_items, game.inventory
	if not taking then
		source, destination = destination, source
	end

	local index = find_item(source, name)
	if not index then
		say(game, taking and "no_item" or "not_carrying", name)
		return
	end

	table.insert(destination, table.remove(source, index))
	say(game, taking and "picked_up" or "dropped", name)
end

local function item_command(game, action, words)
	local taking = action ~= "drop"
	if not words[2] then
		say(game, taking and "get_what" or "drop_what")
		return
	end

	local name = table.concat(words, " ", 2):gsub("(%a)([%a]*)", function(first, rest)
		return first:upper() .. rest:lower()
	end)
	transfer_item(game, name, taking)
end

local function show_inventory(game)
	if #game.inventory == 0 then
		say(game, "inventory_empty")
	else
		say_list(game, "inventory", game.inventory)
	end
end

local function process_command(game, input)
	local words = {}
	for word in input:lower():gmatch("%S+") do
		table.insert(words, word)
	end

	local action = words[1]
	if action == "quit" or action == "exit" then
		say(game, "quit")
		game.active = false
	elseif action == "go" then
		if words[2] then
			move(game, words[2])
		else
			say(game, "go_where")
		end
	elseif action == "get" or action == "take" or action == "drop" then
		item_command(game, action, words)
	elseif action == "look" then
		status(game)
	elseif action == "inventory" or action == "i" then
		show_inventory(game)
	elseif action == "help" then
		say(game, "help")
	elseif action then
		say(game, "unknown", input)
	end
end

local function game_loop(game)
	while game.active and game.current ~= game.treasure do
		status(game)
		io.write(game.messages.prompt)
		io.flush()
		local input = io.read("*l")
		if not input then
			break
		end
		process_command(game, input:match("^%s*(.-)%s*$"))
	end
end

local function main()
	local game = load_game("data.json")
	say(game, "welcome")
	say(game, "goal")
	game_loop(game)
end

main()
