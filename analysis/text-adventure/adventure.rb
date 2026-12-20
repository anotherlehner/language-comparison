require 'json'

class Adventure
  RULE = '-' * 50

  def initialize(data)
    @rooms = data['rooms']
    @messages = data['messages']
    @current = data['start']
    @treasure = data['treasure_room']
    @inventory = []
  end

  def run
    say('welcome')
    say('goal')
    until @current == @treasure
      show_status
      line = prompt
      break unless line && handle(line.strip) != :stop
    end
  end

  private

  def say(key, value = '')
    puts @messages[key].gsub('{}') { value }
  end

  def prompt
    print @messages['prompt']
    $stdout.flush
    gets
  end

  def room
    @rooms[@current]
  end

  def exits
    room['exits']
  end

  def carrying?(*items)
    items.all? { |item| @inventory.include?(item) }
  end

  def title_case(text)
    text.gsub(/[[:alpha:]]+/, &:capitalize)
  end

  def show_status
    puts RULE
    say('location', @current)
    puts room['description']
    say('exits', exits.keys.join(', ')) unless exits.empty?
    say('items', room['items'].join(', ')) unless room['items'].empty?
    puts RULE
  end

  def show_inventory
    if @inventory.empty?
      say('inventory_empty')
    else
      say('inventory', @inventory.join(', '))
    end
  end

  # Returns :stop when the game should end.
  def handle(input)
    words = input.downcase.split
    return if words.empty?

    action, *arguments = words
    case action
    when 'quit', 'exit'
      say('quit')
      :stop
    when 'go'
      arguments.empty? ? say('go_where') : go(arguments.first)
    when 'get', 'take'
      arguments.empty? ? say('get_what') : take(title_case(arguments.join(' ')))
    when 'drop'
      arguments.empty? ? say('drop_what') : drop(title_case(arguments.join(' ')))
    when 'look' then show_status
    when 'inventory', 'i' then show_inventory
    when 'help' then say('help')
    else say('unknown', input)
    end
  end

  def go(direction)
    if @current == 'Entrance Hall' && direction == 'east'
      unlock_door
    elsif chest_openable?
      open_chest(direction)
    elsif exits.key?(direction)
      arrive(exits[direction])
    else
      say('cannot_go', direction)
    end
  end

  def unlock_door
    unless carrying?('Old Key')
      say('door_sealed')
      return
    end

    say('door_opens')
    exits['east'] = 'Storage Room'
    @current = 'Storage Room'
  end

  def chest_openable?
    @current == 'Storage Room' &&
      carrying?('Machete', 'Old Key') &&
      !exits.key?('Treasure Chamber')
  end

  def open_chest(direction)
    say('chest_opens')
    exits['east'] = 'Treasure Chamber'
    if direction == 'east'
      arrive('Treasure Chamber')
    else
      say('path_open')
    end
  end

  def arrive(destination)
    @current = destination
    return unless @current == @treasure

    say('game_over')
    say('win')
    :stop
  end

  def take(item)
    transfer(item, room['items'], @inventory, 'picked_up', 'no_item')
  end

  def drop(item)
    transfer(item, @inventory, room['items'], 'dropped', 'not_carrying')
  end

  def transfer(item, from, to, success_key, failure_key)
    index = from.index(item)
    if index
      to << from.delete_at(index)
      say(success_key, item)
    else
      say(failure_key, item)
    end
  end
end

Adventure.new(JSON.parse(File.read('data.json'))).run
