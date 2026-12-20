-- A simple Text Adventure in Teal (Typed Lua)

-- 1. TYPE DEFINITIONS
-- We define records to structure our game data strictly.

local record Item
    name: string
    description: string
end

local record Room
    id: string
    name: string
    description: string
    exits: {string: string} -- Maps a direction (key) to a room ID (value)
    items: {Item}           -- A list (array) of Items
end

local record GameState
    current_room_id: string
    inventory: {Item}
    is_running: boolean
end

-- 2. GAME DATA
-- Initialize the world map.

local rooms: {string: Room} = {
    ["town_square"] = {
        id = "town_square",
        name = "Town Square",
        description = "You are standing in a bustling town square. A large clock tower looms above.",
        exits = {
            north = "forest_entrance",
            south = "shop"
        },
        items = {}
    },
    ["forest_entrance"] = {
        id = "forest_entrance",
        name = "Forest Entrance",
        description = "The trees are thick here, blocking out most of the sunlight. It's ominous.",
        exits = {
            south = "town_square"
        },
        items = {
            { name = "stick", description = "A sturdy oak branch lying on the ground." },
            { name = "stone", description = "A smooth grey stone." }
        }
    },
    ["shop"] = {
        id = "shop",
        name = "General Store",
        description = "Shelves line the walls, mostly empty. The shopkeeper is napping.",
        exits = {
            north = "town_square"
        },
        items = {
            { name = "potion", description = "A red potion that bubbles slightly." }
        }
    }
}

-- Initialize Global State
local state: GameState = {
    current_room_id = "town_square",
    inventory = {},
    is_running = true
}

-- 3. HELPER FUNCTIONS

local function get_room(id: string): Room
    return rooms[id]
end

local function print_separator()
    print("------------------------------------------------")
end

local function show_room()
    local room = get_room(state.current_room_id)
    if not room then
        print("Error: Room not found!")
        state.is_running = false
        return
    end

    print_separator()
    print("LOCATION: " .. room.name)
    print(room.description)

    -- List Items
    if #room.items > 0 then
        print("\nYou see:")
        for _, item in ipairs(room.items) do
            print(" - " .. item.name .. ": " .. item.description)
        end
    end

    -- List Exits
    local exit_str = "Exits: "
    for dir, _ in pairs(room.exits) do
        exit_str = exit_str .. "[" .. dir .. "] "
    end
    print("\n" .. exit_str)
end

local function show_inventory()
    print_separator()
    print("INVENTORY:")
    if #state.inventory == 0 then
        print("Your pockets are empty.")
    else
        for _, item in ipairs(state.inventory) do
            print(" - " .. item.name)
        end
    end
end

-- 4. COMMAND HANDLERS

local function cmd_move(direction: string)
    local room = get_room(state.current_room_id)
    local next_room_id = room.exits[direction]

    if next_room_id then
        state.current_room_id = next_room_id
        print("You walk " .. direction .. "...")
    else
        print("You can't go that way.")
    end
end

local function cmd_take(item_name: string)
    local room = get_room(state.current_room_id)
    local found_index: integer = 0
    local found_item: Item = nil

    -- Find item in room
    for i, item in ipairs(room.items) do
        if item.name == item_name then
            found_index = i
            found_item = item
            break
        end
    end

    if found_item then
        -- Remove from room, add to inventory
        table.remove(room.items, found_index)
        table.insert(state.inventory, found_item)
        print("You picked up the " .. found_item.name .. ".")
    else
        print("There is no '" .. item_name .. "' here.")
    end
end

local function parse_input(input: string)
    -- Simple split logic
    local parts: {string} = {}
    for part in string.gmatch(input, "%S+") do
        table.insert(parts, part)
    end

    if #parts == 0 then return end

    local command = parts[1]:lower()
    local argument = parts[2] -- can be nil

    if command == "quit" or command == "exit" then
        state.is_running = false
        print("Goodbye!")
    elseif command == "look" then
        show_room()
    elseif command == "inv" or command == "inventory" then
        show_inventory()
    elseif command == "north" or command == "south" or command == "east" or command == "west" then
        cmd_move(command)
    elseif command == "go" and argument then
        cmd_move(argument)
    elseif command == "take" and argument then
        cmd_take(argument)
    elseif command == "help" then
        print("Commands: go [dir], take [item], look, inv, quit")
    else
        print("I don't understand that command.")
    end
end

-- 5. MAIN LOOP

print("Welcome to the Teal Adventure!")
show_room()

while state.is_running do
    io.write("\n> ")
    local input = io.read()
    if input then
        parse_input(input)
    else
        state.is_running = false -- Handle EOF
    end
end

