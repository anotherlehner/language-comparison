require "curses"

class Item
  attr_reader :name, :description

  def initialize(name, description)
    @name = name
    @description = description
  end
end

class Room
  attr_reader :name, :description, :exits, :items

  def initialize(name, description)
    @name = name
    @description = description
    @exits = {}
    @items = []
  end

  def describe
    lines = ["=== #{name.upcase} ===", description]
    lines << "Items here: #{items.map(&:name).join(', ')}" unless items.empty?
    lines << "Exits: #{exits.keys.join(', ')}"
    lines
  end
end

class Game
  def initialize
    build_world
    @inventory = []
    @running = true
    @logs = []
    @current_input = ""
    @mutex = Mutex.new
  end

  def build_world
    hall = Room.new("Grand Hall", "A magnificent hall with vaulted ceilings.")
    library = Room.new("Library", "Towering bookshelves filled with dusty tomes.")
    armory = Room.new("Armory", "Racks of ancient weapons and suits of armor.")

    key = Item.new("key", "A small brass key with intricate engravings.")
    book = Item.new("book", "A spellbook bound in dark leather.")
    shield = Item.new("shield", "A heavy iron shield.")

    hall.items << key
    library.items << book
    armory.items << shield

    hall.exits["north"] = library
    hall.exits["east"] = armory
    library.exits["south"] = hall
    armory.exits["west"] = hall

    @current_room = hall
  end

  def start
    init_ui
    log("Welcome to the Adventure!")
    log("Commands: go [direction], look, take [item], drop [item], inventory, quit")
    @current_room.describe.each { |line| log(line) }

    start_timer

    while @running
      ch = @input_win.getch
      next unless ch
      @mutex.synchronize do
        case ch
        when 10, 13, "\n", "\r"
          cmd = @current_input.strip
          @current_input = ""
          render_input_prompt
          process_command(cmd) unless cmd.empty?
        when 127, 8, "\b", Curses::KEY_BACKSPACE
          @current_input.chop!
          render_input_prompt
        when String
          if ch.bytesize == 1 && ch.ord.between?(32, 126)
            @current_input << ch
            render_input_prompt
          end
        when Integer
          if ch.between?(32, 126)
            @current_input << ch.chr
            render_input_prompt
          end
        end
      end
    end
  ensure
    @timer_thread&.kill
    Curses.close_screen
  end

  private

  def init_ui
    Curses.init_screen
    Curses.cbreak
    Curses.noecho
    Curses.stdscr.keypad(true)

    lines = Curses.lines
    cols = Curses.cols

    @log_height = (lines * 0.75).to_i
    @input_height = lines - @log_height

    @log_win = Curses::Window.new(@log_height, cols, 0, 0)
    @input_win = Curses::Window.new(@input_height, cols, @log_height, 0)
    @input_win.keypad(true)
  end

  def start_timer
    @timer_thread = Thread.new do
      loop do
        sleep 1
        log("[#{Time.now.strftime('%H:%M:%S')}] tick")
      end
    end
  end

  def log(msg)
    @mutex.synchronize do
      msg.to_s.split("\n").each { |line| @logs << line }
      redraw_log
      render_input_prompt
    end
  end

  def redraw_log
    return unless @log_win
    @log_win.clear
    @log_win.box("|", "-")
    @log_win.setpos(0, 2)
    @log_win.addstr(" GAME LOG ")

    max_lines = @log_height - 2
    max_width = Curses.cols - 4
    visible_logs = @logs.last(max_lines)

    visible_logs.each_with_index do |line, idx|
      @log_win.setpos(idx + 1, 2)
      @log_win.addstr(line[0...max_width])
    end

    @log_win.refresh
  end

  def render_input_prompt
    return unless @input_win
    @input_win.clear
    @input_win.box("|", "-")
    @input_win.setpos(0, 2)
    @input_win.addstr(" INPUT AREA ")

    prompt = "> #{@current_input}"
    max_width = Curses.cols - 4
    @input_win.setpos(1, 2)
    @input_win.addstr(prompt[0...max_width])

    cursor_x = [2 + prompt.length, Curses.cols - 2].min
    @input_win.setpos(1, cursor_x)
    @input_win.refresh
  end

  def process_command(input)
    log("> #{input}")
    command, arg = input.downcase.split(" ", 2)

    case command
    when "go", "move"
      move(arg)
    when "north", "south", "east", "west", "n", "s", "e", "w"
      dir = { "n" => "north", "s" => "south", "e" => "east", "w" => "west" }[command] || command
      move(dir)
    when "look", "l"
      @current_room.describe.each { |l| log(l) }
    when "take", "get"
      take_item(arg)
    when "drop"
      drop_item(arg)
    when "inventory", "inv", "i"
      show_inventory
    when "quit", "exit"
      @running = false
      log("Thanks for playing!")
    else
      log("I don't understand that command.")
    end
  end

  def move(direction)
    unless direction
      log("Go where?")
      return
    end

    if (next_room = @current_room.exits[direction])
      @current_room = next_room
      @current_room.describe.each { |l| log(l) }
    else
      log("You cannot go that way.")
    end
  end

  def take_item(item_name)
    unless item_name
      log("Take what?")
      return
    end

    item = @current_room.items.find { |i| i.name.downcase == item_name }
    if item
      @current_room.items.delete(item)
      @inventory << item
      log("You picked up the #{item.name}.")
    else
      log("There is no #{item_name} here.")
    end
  end

  def drop_item(item_name)
    unless item_name
      log("Drop what?")
      return
    end

    item = @inventory.find { |i| i.name.downcase == item_name }
    if item
      @inventory.delete(item)
      @current_room.items << item
      log("You dropped the #{item.name}.")
    else
      log("You are not carrying a #{item_name}.")
    end
  end

  def show_inventory
    if @inventory.empty?
      log("Your inventory is empty.")
    else
      log("Inventory:")
      @inventory.each { |item| log("- #{item.name}: #{item.description}") }
    end
  end
end

Game.new.start
