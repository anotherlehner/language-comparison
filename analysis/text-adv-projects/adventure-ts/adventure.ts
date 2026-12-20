import * as blessed from 'blessed';

// --- Interfaces & Types ---

type Direction = 'north' | 'south' | 'east' | 'west';

interface Room {
    id: string;
    name: string;
    description: string;
    exits: Partial<Record<Direction, string>>; // Maps direction to Room ID
    items: string[];
    locked?: boolean; // If true, cannot enter without unlocking
    lockedMessage?: string;
}

interface GameState {
    currentRoomId: string;
    inventory: string[];
    flags: { [key: string]: boolean }; // To track game events (e.g., door unlocked)
    isPlaying: boolean;
}

// --- Game Data (The World) ---

const world: Record<string, Room> = {
    'entrance': {
        id: 'entrance',
        name: 'Grand Foyer',
        description: 'You are standing in the grand foyer of an old, abandoned mansion. Dust motes dance in the light beams coming from the cracked windows. To the NORTH is a dark hallway. To the SOUTH is the exit, but it has sealed shut behind you.',
        exits: {
            north: 'hallway'
        },
        items: []
    },
    'hallway': {
        id: 'hallway',
        name: 'Dark Hallway',
        description: 'A long, creaky hallway. Portraits of long-dead ancestors seem to watch you. To the WEST is a kitchen. To the EAST is a library. To the NORTH is a heavy, iron-bound door.',
        exits: {
            south: 'entrance',
            west: 'kitchen',
            east: 'library',
            north: 'treasure_room'
        },
        items: []
    },
    'kitchen': {
        id: 'kitchen',
        name: 'Rotting Kitchen',
        description: 'The smell of stale air and mold is strong here. Rusted pots hang from the ceiling. You see a {bold}rusty key{/bold} here.',
        exits: {
            east: 'hallway'
        },
        items: ['rusty_key']
    },
    'library': {
        id: 'library',
        name: 'Dusty Library',
        description: 'Bookshelves tower over you, filled with rotting books. In the center of the room is a reading desk. You spot a {bold}flashlight{/bold}.',
        exits: {
            west: 'hallway'
        },
        items: ['flashlight']
    },
    'treasure_room': {
        id: 'treasure_room',
        name: 'Treasure Room',
        description: 'You have entered the vault! Piles of gold and jewels glitter before you.',
        exits: {
            south: 'hallway'
        },
        items: ['diamond'],
        locked: true,
        lockedMessage: 'The heavy iron door is locked tight. It has a rusty iron keyhole.'
    }
};

// --- TUI Components ---
let screen: any;
let logBox: any;
let inputBox: any;

/**
 * Custom log function that appends text to the scrollable log box.
 * @param text The text to output.
 */
function log(text: string) {
    if (logBox) {
        // Append text followed by a newline for clean logging
        logBox.pushLine(text);
        // Scroll to bottom after new message
        logBox.scrollTo(logBox.getLines().length);
        screen.render();
    } else {
        // Fallback if blessed initialization fails
        console.log(text);
    }
}

// --- Game Engine Class ---

class TextAdventure {
    private state: GameState;

    constructor() {
        this.state = {
            currentRoomId: 'entrance',
            inventory: [],
            flags: {
                treasureDoorUnlocked: false
            },
            isPlaying: true
        };
    }

    /**
     * Initializes the blessed screen and elements.
     */
    private initializeTUI() {
        screen = blessed.screen({
            smartCSR: true, // Use full terminal drawing features
            title: 'CLI Text Adventure'
        });

        // Top panel: Game Output. Set 'bottom' property to push it above the input box.
        logBox = blessed.box({
            top: '0%',
            left: '0%',
            width: '100%',
            bottom: 3, // Leaves 3 lines of space at the bottom for the input box
            content: '',
            tags: true, // Enable blessed markup (like {bold})
            scrollable: true,
            alwaysScroll: true,
            scrollbar: {
                ch: ' ',
                track: {
                    bg: 'cyan'
                },
                style: {
                    inverse: true
                }
            },
            style: {
                fg: 'white',
                bg: 'black',
                border: {
                    fg: 'blue'
                }
            },
            border: {
                type: 'line'
            }
        });

        // Bottom panel: User Input. Set fixed height to ensure proper placement.
        inputBox = blessed.textbox({
            bottom: 0, // Positioned at the very bottom
            left: '0%',
            width: '100%',
            height: 3, // Fixed height of 3 lines (border, label, and input line)
            inputOnFocus: true,
            label: ' Enter Command ',
            keys: true, // Enable key events for navigation
            mouse: true,
            style: {
                fg: 'white',
                bg: 'black',
                border: {
                    fg: 'yellow'
                },
                focus: {
                    border: {
                        fg: 'green'
                    }
                }
            },
            border: {
                type: 'line'
            }
        });

        screen.append(logBox);
        screen.append(inputBox);

        // Handle global exit keys
        screen.key(['escape', 'q', 'C-c'], () => this.quitGame());

        // Handle input submission
        inputBox.on('submit', (text: string) => {
            const trimmedInput = text.trim().toLowerCase();
            this.handleInput(trimmedInput);

            // Clear the input box and prepare for the next command
            inputBox.setValue('');
            inputBox.readInput();
            screen.render();
        });

        // Set focus to the input box immediately
        inputBox.focus();
    }

    /**
     * The main game start function.
     */
    public start() {
        this.initializeTUI();

        log("{bold}==========================================={/bold}");
        log("{bold}      MYSTERY OF THE ABANDONED MANSION      {/bold}");
        log("{bold}==========================================={/bold}");
        log("Commands: look, go [direction], take [item], inv, use [item], quit\n");

        this.printRoom(this.getCurrentRoom());

        // Start reading input after the initial log
        inputBox.readInput();
        screen.render();
    }

    private quitGame() {
        this.state.isPlaying = false;
        log("\n{red-fg}Thanks for playing! Exiting the TUI...{/red-fg}");
        // Wait a moment for the log to render before destroying the screen
        setTimeout(() => {
            screen.destroy();
            process.exit(0);
        }, 500);
    }

    private getCurrentRoom(): Room {
        return world[this.state.currentRoomId];
    }

    private printRoom(room: Room) {
        log(`\n--- {yellow-fg}${room.name}{/yellow-fg} ---`);
        log(room.description);

        if (room.items.length > 0) {
            log(`You see: {green-fg}${room.items.join(', ')}{/green-fg}`);
        }

        const exits = Object.keys(room.exits).join(', ').toUpperCase();
        log(`Exits: {blue-fg}${exits}{/blue-fg}`);
    }

    private handleInput(input: string) {
        if (!this.state.isPlaying) return;

        log(`\n> {magenta-fg}${input}{/magenta-fg}`); // Echo command to log

        const parts = input.split(' ');
        const command = parts[0];
        const argument = parts.slice(1).join(' ');

        switch (command) {
            case 'look':
            case 'l':
                this.printRoom(this.getCurrentRoom());
                break;

            case 'go':
            case 'move':
            case 'walk':
                this.move(argument as Direction);
                break;

            case 'north':
            case 'n':
                this.move('north');
                break;
            case 'south':
            case 's':
                this.move('south');
                break;
            case 'east':
            case 'e':
                this.move('east');
                break;
            case 'west':
            case 'w':
                this.move('west');
                break;

            case 'take':
            case 'grab':
            case 'get':
                this.takeItem(argument);
                break;

            case 'inv':
            case 'inventory':
            case 'i':
                this.showInventory();
                break;

            case 'use':
                this.useItem(argument);
                break;

            case 'quit':
            case 'exit':
                this.quitGame();
                break;

            case 'help':
                log("Available commands: look, go [north/south/east/west], take [item], use [item], inventory, quit");
                break;

            default:
                log("{red-fg}I don't understand that command.{/red-fg}");
        }
    }

    private move(direction: Direction) {
        const room = this.getCurrentRoom();
        const nextRoomId = room.exits[direction];

        if (!nextRoomId) {
            log("You can't go that way.");
            return;
        }

        const nextRoom = world[nextRoomId];

        // check locks
        if (nextRoom.locked && !this.state.flags.treasureDoorUnlocked) {
            log(`{red-fg}${nextRoom.lockedMessage || "The door is locked."}{/red-fg}`);
            return;
        }

        this.state.currentRoomId = nextRoomId;
        this.printRoom(nextRoom);

        // Win condition check
        if (nextRoomId === 'treasure_room') {
            log("\n{green-bg}*** Congratulations! You found the treasure room! ***{/green-bg}");
            log("You grab the diamond and escape through a secret window.");
            log("{green-bg}*** YOU WIN! ***{/green-bg}");
            log("\n{red-fg}Type 'quit' or press 'q' to exit.{/red-fg}");
            this.state.isPlaying = false;
            inputBox.cancel(); // Stop accepting input for commands
        }
    }

    private takeItem(itemName: string) {
        const room = this.getCurrentRoom();
        const itemIndex = room.items.indexOf(itemName);

        if (itemIndex > -1) {
            room.items.splice(itemIndex, 1);
            this.state.inventory.push(itemName);
            log(`You picked up the {green-fg}${itemName}{/green-fg}.`);
        } else {
            log("You don't see that here.");
        }
    }

    private showInventory() {
        if (this.state.inventory.length === 0) {
            log("You are not carrying anything.");
        } else {
            log(`Inventory: {green-fg}${this.state.inventory.join(', ')}{/green-fg}`);
        }
    }

    private useItem(itemName: string) {
        if (!this.state.inventory.includes(itemName)) {
            log("You don't have that.");
            return;
        }

        const room = this.getCurrentRoom();

        // Item Logic
        if (itemName === 'rusty_key') {
            if (room.id === 'hallway') {
                if (this.state.flags.treasureDoorUnlocked) {
                    log("The door is already unlocked.");
                    return;
                }
                log("{yellow-fg}You insert the rusty key into the iron door to the north. With a loud CLICK, it unlocks!{/yellow-fg}");
                this.state.flags.treasureDoorUnlocked = true;
                // Update the locked status in real-time logic
                world['treasure_room'].locked = false;
            } else {
                log("You can't use the rusty key here.");
            }
        } else if (itemName === 'flashlight') {
            log("You click the flashlight on. It helps you see the cobwebs better.");
        } else {
            log("{red-fg}Nothing happens.{/red-fg}");
        }
    }
}

function logCurrentTime(): void {
    const now = new Date();
    // Format the time as a readable string
    const timeString = now.toLocaleTimeString('en-US', {
        hour: '2-digit',
        minute: '2-digit',
        second: '2-digit',
        hour12: false // Use 24-hour format for consistency
    });

    // Log the current time
    log(`[HEARTBEAT] Current Time: ${timeString}`);
}

// --- Start Game ---
const game = new TextAdventure();

// Catch errors during TUI setup or command execution
try {
    game.start();
    const intervalId = setInterval(logCurrentTime, 1000);
} catch (error) {
    console.error("An error occurred during game execution, likely due to TUI environment issues.", error);
    process.exit(1);
}