use indexmap::IndexMap;
use serde::Deserialize;
use std::collections::HashMap;
use std::error::Error;
use std::fs::File;
use std::io::{self, Write};

#[derive(Deserialize)]
struct Room {
    description: String,
    exits: IndexMap<String, String>,
    items: Vec<String>,
}

#[derive(Deserialize)]
struct World {
    start: String,
    treasure_room: String,
    rooms: HashMap<String, Room>,
    messages: HashMap<String, String>,
}

struct Game {
    world: World,
    current: String,
    inventory: Vec<String>,
    active: bool,
}

impl Game {
    fn new(world: World) -> Self {
        Self {
            current: world.start.clone(),
            world,
            inventory: Vec::new(),
            active: true,
        }
    }

    fn has_item(&self, item: &str) -> bool {
        self.inventory.iter().any(|carried| carried == item)
    }

    fn enter_room(&mut self, destination: String) {
        self.current = destination;
        if self.current == self.world.treasure_room {
            say(&self.world.messages, "game_over", "");
            say(&self.world.messages, "win", "");
            self.active = false;
        }
    }

    fn move_player(&mut self, direction: &str) {
        let direction = direction.to_lowercase();
        let current = self.current.clone();

        if current == "Entrance Hall" && direction == "east" {
            if self.has_item("Old Key") {
                say(&self.world.messages, "door_opens", "");
                self.world.rooms.get_mut(&current).unwrap().exits.insert(
                    "east".into(),
                    "Storage Room".into(),
                );
                self.enter_room("Storage Room".into());
            } else {
                say(&self.world.messages, "door_sealed", "");
            }
        } else if current == "Storage Room"
            && self.has_item("Machete")
            && self.has_item("Old Key")
            && !self.world.rooms[&current]
                .exits
                .contains_key("Treasure Chamber")
        {
            say(&self.world.messages, "chest_opens", "");
            self.world.rooms.get_mut(&current).unwrap().exits.insert(
                "east".into(),
                "Treasure Chamber".into(),
            );
            if direction == "east" {
                self.enter_room("Treasure Chamber".into());
            } else {
                say(&self.world.messages, "path_open", "");
            }
        } else if let Some(destination) = self.world.rooms[&current].exits.get(&direction).cloned()
        {
            self.enter_room(destination);
        } else {
            say(&self.world.messages, "cannot_go", &direction);
        }
    }

    fn transfer_item(&mut self, item_name: &str, taking: bool) {
        let item = title(item_name);
        let current = self.current.clone();
        let index = if taking {
            self.world.rooms[&current]
                .items
                .iter()
                .position(|carried| carried == &item)
        } else {
            self.inventory
                .iter()
                .position(|carried| carried == &item)
        };

        let Some(index) = index else {
            let message = if taking { "no_item" } else { "not_carrying" };
            say(&self.world.messages, message, &item);
            return;
        };

        if taking {
            let room = self.world.rooms.get_mut(&current).unwrap();
            self.inventory.push(room.items.remove(index));
            say(&self.world.messages, "picked_up", &item);
        } else {
            let dropped = self.inventory.remove(index);
            self.world.rooms.get_mut(&current).unwrap().items.push(dropped);
            say(&self.world.messages, "dropped", &item);
        }
    }

    fn show_inventory(&self) {
        if self.inventory.is_empty() {
            say(&self.world.messages, "inventory_empty", "");
        } else {
            say(
                &self.world.messages,
                "inventory",
                &self.inventory.join(", "),
            );
        }
    }

    fn process_command(&mut self, command: &str) {
        let lower = command.to_lowercase();
        let words: Vec<_> = lower.split_whitespace().collect();
        let Some(&verb) = words.first() else {
            return;
        };

        match verb {
            "quit" | "exit" => {
                say(&self.world.messages, "quit", "");
                self.active = false;
            }
            "look" => display_status(self),
            "help" => say(&self.world.messages, "help", ""),
            "inventory" | "i" => self.show_inventory(),
            "go" => {
                if let Some(&direction) = words.get(1) {
                    self.move_player(direction);
                } else {
                    say(&self.world.messages, "go_where", "");
                }
            }
            "get" | "take" | "drop" => {
                let taking = verb != "drop";
                if words.len() < 2 {
                    let message = if taking { "get_what" } else { "drop_what" };
                    say(&self.world.messages, message, "");
                } else {
                    self.transfer_item(&words[1..].join(" "), taking);
                }
            }
            _ => say(&self.world.messages, "unknown", command),
        }
    }
}

fn title(text: &str) -> String {
    let mut at_word_start = true;
    let mut result = String::new();
    for c in text.chars() {
        if c.is_alphabetic() {
            if at_word_start {
                result.extend(c.to_uppercase());
            } else {
                result.extend(c.to_lowercase());
            }
        } else {
            result.push(c);
        }
        at_word_start = !c.is_alphabetic();
    }
    result
}

fn say(messages: &HashMap<String, String>, key: &str, value: &str) {
    println!("{}", messages[key].replace("{}", value));
}

fn say_list(messages: &HashMap<String, String>, key: &str, values: &[String]) {
    if !values.is_empty() {
        say(messages, key, &values.join(", "));
    }
}

fn display_status(game: &Game) {
    let room = &game.world.rooms[&game.current];
    println!("{}", "-".repeat(50));
    say(&game.world.messages, "location", &game.current);
    println!("{}", room.description);
    let exits: Vec<_> = room.exits.keys().cloned().collect();
    say_list(&game.world.messages, "exits", &exits);
    say_list(&game.world.messages, "items", &room.items);
    println!("{}", "-".repeat(50));
}

fn load_world(path: &str) -> Result<World, Box<dyn Error>> {
    Ok(serde_json::from_reader(File::open(path)?)?)
}

fn run_game(game: &mut Game) -> io::Result<()> {
    while game.active && game.current != game.world.treasure_room {
        display_status(game);
        print!("{}", game.world.messages["prompt"]);
        io::stdout().flush()?;

        let mut line = String::new();
        if io::stdin().read_line(&mut line)? == 0 {
            break;
        }
        game.process_command(line.trim());
    }
    Ok(())
}

fn main() -> Result<(), Box<dyn Error>> {
    let world = load_world("data.json")?;
    let mut game = Game::new(world);
    say(&game.world.messages, "welcome", "");
    say(&game.world.messages, "goal", "");
    run_game(&mut game)?;
    Ok(())
}
