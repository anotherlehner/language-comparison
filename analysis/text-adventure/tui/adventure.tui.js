const blessed = require('blessed');

const world = {
    entrance: {
        id: 'entrance',
        name: 'Grand Foyer',
        description: 'You are standing in the grand foyer of an old, abandoned mansion. Dust motes dance in the light beams coming from the cracked windows. To the NORTH is a dark hallway. To the SOUTH is the exit, but it has sealed shut behind you.',
        exits: { north: 'hallway' },
        items: []
    },
    hallway: {
        id: 'hallway',
        name: 'Dark Hallway',
        description: 'A long, creaky hallway. Portraits of long-dead ancestors seem to watch you. To the WEST is a kitchen. To the EAST is a library. To the NORTH is a heavy, iron-bound door.',
        exits: { south: 'entrance', west: 'kitchen', east: 'library', north: 'treasure_room' },
        items: []
    },
    kitchen: {
        id: 'kitchen',
        name: 'Rotting Kitchen',
        description: 'The smell of stale air and mold is strong here. Rusted pots hang from the ceiling. You see a {bold}rusty key{/bold} here.',
        exits: { east: 'hallway' },
        items: ['rusty_key']
    },
    library: {
        id: 'library',
        name: 'Dusty Library',
        description: 'Bookshelves tower over you, filled with rotting books. In the center of the room is a reading desk. You spot a {bold}flashlight{/bold}.',
        exits: { west: 'hallway' },
        items: ['flashlight']
    },
    treasure_room: {
        id: 'treasure_room',
        name: 'Treasure Room',
        description: 'You have entered the vault! Piles of gold and jewels glitter before you.',
        exits: { south: 'hallway' },
        items: ['diamond'],
        locked: true,
        lockedMessage: 'The heavy iron door is locked tight. It has a rusty iron keyhole.'
    }
};

class TextAdventure {
    constructor() {
        this.currentRoomId = 'entrance';
        this.inventory = [];
        this.treasureDoorUnlocked = false;
        this.isPlaying = true;
    }

    start() {
        this.screen = blessed.screen({ smartCSR: true, title: 'CLI Text Adventure' });
        this.logBox = blessed.box({
            top: '0%', left: '0%', width: '100%', bottom: 3,
            content: '', tags: true, scrollable: true, alwaysScroll: true,
            scrollbar: { ch: ' ', track: { bg: 'cyan' }, style: { inverse: true } },
            style: { fg: 'white', bg: 'black', border: { fg: 'blue' } },
            border: { type: 'line' }
        });
        this.inputBox = blessed.textbox({
            bottom: 0, left: '0%', width: '100%', height: 3,
            inputOnFocus: true, label: ' Enter Command ', keys: true, mouse: true,
            style: {
                fg: 'white', bg: 'black', border: { fg: 'yellow' },
                focus: { border: { fg: 'green' } }
            },
            border: { type: 'line' }
        });
        this.screen.append(this.logBox);
        this.screen.append(this.inputBox);
        this.screen.key(['escape', 'q', 'C-c'], () => this.quit());
        this.inputBox.on('submit', text => {
            this.handleInput(text.trim().toLowerCase());
            this.inputBox.setValue('');
            this.inputBox.readInput();
            this.screen.render();
        });
        this.inputBox.focus();

        this.log('{bold}==========================================={/bold}');
        this.log('{bold}      MYSTERY OF THE ABANDONED MANSION      {/bold}');
        this.log('{bold}==========================================={/bold}');
        this.log('Commands: look, go [direction], take [item], drop [item], inventory, use [item], quit\n');
        this.printRoom();
        this.inputBox.readInput();
        this.screen.render();
    }

    log(text) {
        this.logBox.pushLine(text);
        this.logBox.scrollTo(this.logBox.getLines().length);
        this.screen.render();
    }

    quit() {
        this.isPlaying = false;
        this.log('\n{red-fg}Thanks for playing! Exiting the TUI...{/red-fg}');
        setTimeout(() => {
            this.screen.destroy();
            process.exit(0);
        }, 500);
    }

    printRoom() {
        const room = world[this.currentRoomId];
        this.log(`\n--- {yellow-fg}${room.name}{/yellow-fg} ---`);
        this.log(room.description);
        if (room.items.length) this.log(`You see: {green-fg}${room.items.join(', ')}{/green-fg}`);
        this.log(`Exits: {blue-fg}${Object.keys(room.exits).join(', ').toUpperCase()}{/blue-fg}`);
    }

    handleInput(input) {
        if (!this.isPlaying) return;
        this.log(`\n> {magenta-fg}${input}{/magenta-fg}`);
        const [command, ...args] = input.split(' ');
        const argument = args.join(' ');

        switch (command) {
            case 'look': case 'l': this.printRoom(); break;
            case 'go': case 'move': case 'walk': this.move(argument); break;
            case 'north': case 'n': this.move('north'); break;
            case 'south': case 's': this.move('south'); break;
            case 'east': case 'e': this.move('east'); break;
            case 'west': case 'w': this.move('west'); break;
            case 'take': case 'grab': case 'get': this.take(argument); break;
            case 'drop': this.drop(argument); break;
            case 'inv': case 'inventory': case 'i': this.showInventory(); break;
            case 'use': this.use(argument); break;
            case 'quit': case 'exit': this.quit(); break;
            case 'help':
                this.log('Available commands: look, go [north/south/east/west], take [item], drop [item], use [item], inventory, quit');
                break;
            default: this.log("{red-fg}I don't understand that command.{/red-fg}");
        }
    }

    move(direction) {
        const nextId = world[this.currentRoomId].exits[direction];
        if (!nextId) {
            this.log("You can't go that way.");
            return;
        }
        const nextRoom = world[nextId];
        if (nextRoom.locked && !this.treasureDoorUnlocked) {
            this.log(`{red-fg}${nextRoom.lockedMessage || 'The door is locked.'}{/red-fg}`);
            return;
        }
        this.currentRoomId = nextId;
        this.printRoom();
        if (nextId === 'treasure_room') {
            this.log('\n{green-bg}*** Congratulations! You found the treasure room! ***{/green-bg}');
            this.log('You grab the diamond and escape through a secret window.');
            this.log('{green-bg}*** YOU WIN! ***{/green-bg}');
            this.log("\n{red-fg}Type 'quit' or press 'q' to exit.{/red-fg}");
            this.isPlaying = false;
            this.inputBox.cancel();
        }
    }

    take(item) {
        const items = world[this.currentRoomId].items;
        const index = items.indexOf(item);
        if (index < 0) {
            this.log("You don't see that here.");
            return;
        }
        items.splice(index, 1);
        this.inventory.push(item);
        this.log(`You picked up the {green-fg}${item}{/green-fg}.`);
    }

    drop(item) {
        const index = this.inventory.indexOf(item);
        if (index < 0) {
            this.log(item ? `You aren't carrying ${item}.` : 'Drop what?');
            return;
        }
        this.inventory.splice(index, 1);
        world[this.currentRoomId].items.push(item);
        this.log(`You dropped the {green-fg}${item}{/green-fg}.`);
    }

    showInventory() {
        this.log(this.inventory.length
            ? `Inventory: {green-fg}${this.inventory.join(', ')}{/green-fg}`
            : 'You are not carrying anything.');
    }

    use(item) {
        if (this.inventory.indexOf(item) < 0) {
            this.log("You don't have that.");
        } else if (item === 'rusty_key' && this.currentRoomId !== 'hallway') {
            this.log("You can't use the rusty key here.");
        } else if (item === 'rusty_key' && this.treasureDoorUnlocked) {
            this.log('The door is already unlocked.');
        } else if (item === 'rusty_key') {
            this.log('{yellow-fg}You insert the rusty key into the iron door to the north. With a loud CLICK, it unlocks!{/yellow-fg}');
            this.treasureDoorUnlocked = true;
            world.treasure_room.locked = false;
        } else if (item === 'flashlight') {
            this.log('You click the flashlight on. It helps you see the cobwebs better.');
        } else {
            this.log('{red-fg}Nothing happens.{/red-fg}');
        }
    }
}

try {
    const game = new TextAdventure();
    game.start();
    setInterval(() => {
        const time = new Date().toLocaleTimeString('en-US', {
            hour: '2-digit', minute: '2-digit', second: '2-digit', hour12: false
        });
        game.log(`[HEARTBEAT] Current Time: ${time}`);
    }, 1000);
} catch (error) {
    console.error('An error occurred during game execution, likely due to TUI environment issues.', error);
    process.exit(1);
}
