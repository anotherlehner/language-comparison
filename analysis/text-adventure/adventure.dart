import 'dart:convert';
import 'dart:io';

const rule = '--------------------------------------------------';

class Adventure {
  Adventure(Map<String, dynamic> data)
    : rooms = data['rooms'] as Map<String, dynamic>,
      messages = (data['messages'] as Map).cast<String, String>(),
      treasure = data['treasure_room'] as String,
      current = data['start'] as String;

  final Map<String, dynamic> rooms;
  final Map<String, String> messages;
  final String treasure;
  final List<String> inventory = [];
  String current;
  bool active = true;

  Map<String, dynamic> get room => rooms[current] as Map<String, dynamic>;

  Map<String, dynamic> get exits => room['exits'] as Map<String, dynamic>;

  List<dynamic> get items => room['items'] as List<dynamic>;

  void say(String key, [String value = '']) {
    print(messages[key]!.replaceAll('{}', value));
  }

  bool carrying(List<String> wanted) => wanted.every(inventory.contains);

  void run() {
    say('welcome');
    say('goal');
    while (active && current != treasure) {
      status();
      stdout.write(messages['prompt']);
      final line = stdin.readLineSync();
      if (line == null) break;
      handle(line.trim());
    }
  }

  void status() {
    print(rule);
    say('location', current);
    print(room['description']);
    if (exits.isNotEmpty) say('exits', exits.keys.join(', '));
    if (items.isNotEmpty) say('items', items.join(', '));
    print(rule);
  }

  void showInventory() {
    if (inventory.isEmpty) {
      say('inventory_empty');
    } else {
      say('inventory', inventory.join(', '));
    }
  }

  void arrive(String place) {
    current = place;
    if (current == treasure) {
      say('game_over');
      say('win');
      active = false;
    }
  }

  bool get chestOpenable =>
      current == 'Storage Room' &&
      carrying(['Machete', 'Old Key']) &&
      !exits.containsKey('Treasure Chamber');

  void go(String direction) {
    if (current == 'Entrance Hall' && direction == 'east') {
      if (!carrying(['Old Key'])) {
        say('door_sealed');
        return;
      }
      say('door_opens');
      exits['east'] = 'Storage Room';
      current = 'Storage Room';
    } else if (chestOpenable) {
      say('chest_opens');
      exits['east'] = 'Treasure Chamber';
      if (direction == 'east') {
        arrive('Treasure Chamber');
      } else {
        say('path_open');
      }
    } else if (exits.containsKey(direction)) {
      arrive(exits[direction] as String);
    } else {
      say('cannot_go', direction);
    }
  }

  void transfer(String name, {required bool dropping}) {
    final item = titleCase(name);
    final List<dynamic> from = dropping ? inventory : items;
    final List<dynamic> to = dropping ? items : inventory;
    if (!from.remove(item)) {
      say(dropping ? 'not_carrying' : 'no_item', item);
      return;
    }
    to.add(item);
    say(dropping ? 'dropped' : 'picked_up', item);
  }

  void handle(String command) {
    if (command.isEmpty) return;
    final [action, ...arguments] = command.toLowerCase().split(RegExp(r'\s+'));
    final argument = arguments.join(' ');
    switch (action) {
      case 'quit' || 'exit':
        say('quit');
        active = false;
      case 'look':
        status();
      case 'help':
        say('help');
      case 'inventory' || 'i':
        showInventory();
      case 'go':
        argument.isEmpty ? say('go_where') : go(arguments.first);
      case 'get' || 'take' || 'drop':
        final dropping = action == 'drop';
        if (argument.isEmpty) {
          say(dropping ? 'drop_what' : 'get_what');
        } else {
          transfer(argument, dropping: dropping);
        }
      default:
        say('unknown', command);
    }
  }
}

String titleCase(String text) {
  final result = StringBuffer();
  var wordStart = true;
  for (final letter in text.runes.map(String.fromCharCode)) {
    final isLetter = letter.toUpperCase() != letter.toLowerCase();
    result.write(wordStart ? letter.toUpperCase() : letter.toLowerCase());
    wordStart = !isLetter;
  }
  return result.toString();
}

void main() {
  final data = jsonDecode(File('data.json').readAsStringSync());
  Adventure(data as Map<String, dynamic>).run();
}
