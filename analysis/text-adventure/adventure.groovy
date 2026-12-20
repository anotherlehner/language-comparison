import groovy.json.JsonSlurper

class Adventure {
    static final String RULE = '-' * 50

    Map rooms
    Map messages
    String current
    String treasure
    List<String> inventory = []
    BufferedReader reader

    Adventure(Map data, BufferedReader reader = System.in.newReader()) {
        this.rooms = data.rooms ?: [:]
        this.messages = data.messages ?: [:]
        this.current = data.start
        this.treasure = data.treasure_room
        this.reader = reader
    }

    void run() {
        say('welcome')
        say('goal')
        while (current != treasure) {
            showStatus()
            String line = prompt()
            if (line == null || handle(line.trim()) == :stop)
                break
        }
    }

    private void say(String key, Object value = '') {
        String template = messages[key]?.toString() ?: ''
        println template.replace('{}', value?.toString() ?: '')
    }

    private String prompt() {
        print(messages.prompt ?: '')
        System.out.flush()
        reader.readLine()
    }

    private Map getRoom() {
        rooms[current] ?: [:]
    }

    private Map getExits() {
        Map roomExits = room.exits
        if (roomExits == null) {
            roomExits = [:]
            room.exits = roomExits
        }
        return roomExits
    }

    private List<String> getRoomItems() {
        List<String> items = room.items
        if (items == null) {
            items = []
            room.items = items
        }
        return items
    }

    private boolean carrying(String... items) {
        items.every { item -> inventory.contains(item) }
    }

    private String titleCase(String text) {
        text.replaceAll(/\p{Alpha}+/) { word ->
            word.toLowerCase().capitalize()
        }
    }

    private void showStatus() {
        println RULE
        say('location', current)
        if (room.description != null)
            println room.description
        if (!exits.isEmpty())
            say('exits', exits.keySet().join(', '))
        if (!roomItems.isEmpty())
            say('items', roomItems.join(', '))
        println RULE
    }

    private void showInventory() {
        if (inventory.isEmpty())
            say('inventory_empty')
        else
            say('inventory', inventory.join(', '))
    }

    // Returns :stop when the game should end.
    private Object handle(String input) {
        List<String> words = input.toLowerCase().split(/\s+/).findAll { !it.isEmpty() }
        if (words.isEmpty())
            return null

        String action = words.first()
        List<String> arguments = words.size() > 1 ? words[1..-1] : []

        switch (action) {
            case ['quit', 'exit']:
                say('quit')
                return :stop
            case 'go':
                if (arguments.isEmpty())
                    say('go_where')
                else
                    return go(arguments.first())
                break
            case ['get', 'take']:
                if (arguments.isEmpty())
                    say('get_what')
                else
                    take(titleCase(arguments.join(' ')))
                break
            case 'drop':
                if (arguments.isEmpty())
                    say('drop_what')
                else
                    drop(titleCase(arguments.join(' ')))
                break
            case 'look':
                showStatus()
                break
            case ['inventory', 'i']:
                showInventory()
                break
            case 'help':
                say('help')
                break
            default:
                say('unknown', input)
        }
        return null
    }

    private Object go(String direction) {
        if (current == 'Entrance Hall' && direction == 'east') {
            unlockDoor()
            return null
        } else if (isChestOpenable())
            return openChest(direction)
        else if (exits.containsKey(direction))
            return arrive(exits[direction]?.toString())
        else {
            say('cannot_go', direction)
            return null
        }
    }

    private void unlockDoor() {
        if (!carrying('Old Key')) {
            say('door_sealed')
            return
        }

        say('door_opens')
        exits['east'] = 'Storage Room'
        current = 'Storage Room'
    }

    private boolean isChestOpenable() {
        current == 'Storage Room' &&
            carrying('Machete', 'Old Key') &&
            !exits.containsValue('Treasure Chamber')
    }

    private Object openChest(String direction) {
        say('chest_opens')
        exits['east'] = 'Treasure Chamber'
        if (direction == 'east')
            return arrive('Treasure Chamber')
        else {
            say('path_open')
            return null
        }
    }

    private Object arrive(String destination) {
        current = destination
        if (current == treasure) {
            say('game_over')
            say('win')
            return :stop
        }
        return null
    }

    private void take(String item) {
        transfer(item, roomItems, inventory, 'picked_up', 'no_item')
    }

    private void drop(String item) {
        transfer(item, inventory, roomItems, 'dropped', 'not_carrying')
    }

    private void transfer(String item, List<String> from, List<String> to, String successKey, String failureKey) {
        int index = from.indexOf(item)
        if (index >= 0) {
            to << from.remove(index)
            say(successKey, item)
        } else {
            say(failureKey, item)
        }
    }
}

Map data = new JsonSlurper().parse(new File('data.json')) as Map
new Adventure(data).run()