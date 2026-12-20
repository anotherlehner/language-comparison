using JSON, OrderedCollections

mutable struct Game{R, M}
    rooms::R
    messages::M
    current::String
    treasure::String
    inventory::Vector{String}
    active::Bool
end

function load_game(path = "data.json")
    data = JSON.parsefile(path; dicttype = OrderedDict)
    Game(
        data["rooms"],
        data["messages"],
        data["start"],
        data["treasure_room"],
        String[],
        true,
    )
end

function say(game::Game, key, value = "")
    println(replace(game.messages[key], "{}" => value))
end

function say_list(game::Game, key, values)
    if !isempty(values)
        say(game, key, join(values, ", "))
    end
end

current_room(game::Game) = game.rooms[game.current]

function status(game::Game)
    room = current_room(game)
    println("-" ^ 50)
    say(game, "location", game.current)
    println(room["description"])
    say_list(game, "exits", keys(room["exits"]))
    say_list(game, "items", room["items"])
    println("-" ^ 50)
end

function enter!(game::Game, destination)
    game.current = destination
    if game.current == game.treasure
        say(game, "game_over")
        say(game, "win")
        game.active = false
    end
end

has_item(game::Game, item) = item in game.inventory

function move!(game::Game, direction)
    exits = current_room(game)["exits"]
    if game.current == "Entrance Hall" && direction == "east"
        if has_item(game, "Old Key")
            say(game, "door_opens")
            exits["east"] = "Storage Room"
            game.current = "Storage Room"
        else
            say(game, "door_sealed")
        end
    elseif game.current == "Storage Room" &&
           has_item(game, "Machete") &&
           has_item(game, "Old Key") &&
           !haskey(exits, "Treasure Chamber")
        say(game, "chest_opens")
        exits["east"] = "Treasure Chamber"
        if direction == "east"
            enter!(game, "Treasure Chamber")
        else
            say(game, "path_open")
        end
    elseif haskey(exits, direction)
        enter!(game, exits[direction])
    else
        say(game, "cannot_go", direction)
    end
end

function transfer_item!(game::Game, action, name)
    room_items = current_room(game)["items"]
    taking = action != "drop"
    source, destination =
        taking ? (room_items, game.inventory) : (game.inventory, room_items)
    index = findfirst(==(name), source)

    if isnothing(index)
        say(game, taking ? "no_item" : "not_carrying", name)
    else
        deleteat!(source, index)
        push!(destination, name)
        say(game, taking ? "picked_up" : "dropped", name)
    end
end

function item_command!(game::Game, action, args)
    taking = action != "drop"
    if isempty(args)
        say(game, taking ? "get_what" : "drop_what")
        return
    end

    name = titlecase(join(args, " "); wordsep = c -> !isletter(c))
    transfer_item!(game, action, name)
end

function show_inventory(game::Game)
    if isempty(game.inventory)
        say(game, "inventory_empty")
    else
        say_list(game, "inventory", game.inventory)
    end
end

function process_command!(game::Game, command)
    words = split(lowercase(command))
    isempty(words) && return

    action = words[1]
    args = words[2:end]
    if action in ("quit", "exit")
        say(game, "quit")
        game.active = false
    elseif action == "go"
        isempty(args) ? say(game, "go_where") : move!(game, args[1])
    elseif action in ("get", "take", "drop")
        item_command!(game, action, args)
    elseif action == "look"
        status(game)
    elseif action in ("inventory", "i")
        show_inventory(game)
    elseif action == "help"
        say(game, "help")
    else
        say(game, "unknown", command)
    end
end

function game_loop!(game::Game)
    while game.active && game.current != game.treasure
        status(game)
        print(game.messages["prompt"])
        flush(stdout)
        eof(stdin) && break
        process_command!(game, strip(readline(stdin)))
    end
end

function main()
    game = load_game()
    say(game, "welcome")
    say(game, "goal")
    game_loop!(game)
end

main()
