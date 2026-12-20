local _tl_compat; if (tonumber((_VERSION or ''):match('[%d.]*$')) or 0) < 5.3 then local p, m = pcall(require, 'compat53.module'); if p then _tl_compat = m end end; local io = _tl_compat and _tl_compat.io or io; local ipairs = _tl_compat and _tl_compat.ipairs or ipairs; local pairs = _tl_compat and _tl_compat.pairs or pairs; local string = _tl_compat and _tl_compat.string or string; local table = _tl_compat and _tl_compat.table or table


























local rooms = {
   ["town_square"] = {
      id = "town_square",
      name = "Town Square",
      description = "You are standing in a bustling town square. A large clock tower looms above.",
      exits = {
         north = "forest_entrance",
         south = "shop",
      },
      items = {},
   },
   ["forest_entrance"] = {
      id = "forest_entrance",
      name = "Forest Entrance",
      description = "The trees are thick here, blocking out most of the sunlight. It's ominous.",
      exits = {
         south = "town_square",
      },
      items = {
         { name = "stick", description = "A sturdy oak branch lying on the ground." },
         { name = "stone", description = "A smooth grey stone." },
      },
   },
   ["shop"] = {
      id = "shop",
      name = "General Store",
      description = "Shelves line the walls, mostly empty. The shopkeeper is napping.",
      exits = {
         north = "town_square",
      },
      items = {
         { name = "potion", description = "A red potion that bubbles slightly." },
      },
   },
}


local state = {
   current_room_id = "town_square",
   inventory = {},
   is_running = true,
}



local function get_room(id)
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


   if #room.items > 0 then
      print("\nYou see:")
      for _, item in ipairs(room.items) do
         print(" - " .. item.name .. ": " .. item.description)
      end
   end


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



local function cmd_move(direction)
   local room = get_room(state.current_room_id)
   local next_room_id = room.exits[direction]

   if next_room_id then
      state.current_room_id = next_room_id
      print("You walk " .. direction .. "...")
   else
      print("You can't go that way.")
   end
end

local function cmd_take(item_name)
   local room = get_room(state.current_room_id)
   local found_index = 0
   local found_item = nil


   for i, item in ipairs(room.items) do
      if item.name == item_name then
         found_index = i
         found_item = item
         break
      end
   end

   if found_item then

      table.remove(room.items, found_index)
      table.insert(state.inventory, found_item)
      print("You picked up the " .. found_item.name .. ".")
   else
      print("There is no '" .. item_name .. "' here.")
   end
end

local function parse_input(input)

   local parts = {}
   for part in string.gmatch(input, "%S+") do
      table.insert(parts, part)
   end

   if #parts == 0 then return end

   local command = parts[1]:lower()
   local argument = parts[2]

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



print("Welcome to the Teal Adventure!")
show_room()

while state.is_running do
   io.write("\n> ")
   local input = io.read()
   if input then
      parse_input(input)
   else
      state.is_running = false
   end
end
