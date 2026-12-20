use anyhow::Result;
use crossterm::{
    event::{self, Event, KeyCode, KeyEventKind},
    terminal::{disable_raw_mode, enable_raw_mode},
    ExecutableCommand,
};

use ratatui::{
    backend::CrosstermBackend,
    layout::{Constraint, Layout},
    style::{Color, Style, Stylize},
    text::Line,
    widgets::{Block, Borders, List, ListItem, Paragraph},
    Frame, Terminal,
};

use std::{
    collections::HashMap,
    io::{self, stdout},
    time::Duration,
};

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
enum Room {
    Entrance,
    Hallway,
    Library,
    Garden,
    Dungeon,
}

struct RoomData {
    name: &'static str,
    description: &'static str,
    exits: Vec<(&'static str, Room)>,
    items: Vec<String>,
}

struct App {
    logs: Vec<String>,
    input: String,
    player_room: Room,
    inventory: Vec<String>,
    world: HashMap<Room, RoomData>,
    game_over: bool,
}

impl App {
    fn new() -> Self {
        let room = |name, description, exits, items: &[&str]| RoomData {
            name,
            description,
            exits,
            items: items.iter().map(|item| item.to_string()).collect(),
        };
        let world = HashMap::from([
            (
                Room::Entrance,
                room(
                    "Entrance",
                    "You stand in an old stone entrance chamber.",
                    vec![("north", Room::Hallway), ("south", Room::Garden)],
                    &[],
                ),
            ),
            (
                Room::Hallway,
                room(
                    "Hallway",
                    "A narrow hallway connects the entrance to older rooms.",
                    vec![
                        ("south", Room::Entrance),
                        ("east", Room::Library),
                        ("west", Room::Dungeon),
                    ],
                    &[],
                ),
            ),
            (
                Room::Library,
                room(
                    "Library",
                    "Dusty books fill the shelves. A brass key rests on a table.",
                    vec![("west", Room::Hallway)],
                    &["key"],
                ),
            ),
            (
                Room::Garden,
                room(
                    "Garden",
                    "A quiet garden grows beneath an open sky.",
                    vec![("north", Room::Entrance)],
                    &["torch"],
                ),
            ),
            (
                Room::Dungeon,
                room(
                    "Dungeon",
                    "A damp dungeon lies beyond the hallway.",
                    vec![("east", Room::Hallway)],
                    &["note"],
                ),
            ),
        ]);

        let mut app = App {
            logs: Vec::new(),
            input: String::new(),
            player_room: Room::Entrance,
            inventory: Vec::new(),
            world,
            game_over: false,
        };
        app.add_log("Welcome to the Ratatui Adventure!");
        app.add_log("Type 'help' for commands, or 'quit' to exit.");
        app.describe_current_room();
        app
    }

    fn add_log(&mut self, message: impl Into<String>) {
        if self.logs.len() > 100 {
            self.logs.remove(0);
        }
        self.logs.push(message.into());
    }

    fn describe_current_room(&mut self) {
        if let Some(room) = self.world.get(&self.player_room) {
            let exits = room
                .exits
                .iter()
                .map(|(direction, _)| *direction)
                .collect::<Vec<_>>()
                .join(", ");
            let items = if room.items.is_empty() {
                "Items: none".to_string()
            } else {
                format!("Items: {}", room.items.join(", "))
            };
            let lines = [
                format!("=== {} ===", room.name),
                room.description.to_string(),
                format!("Exits: {}", exits),
                items,
            ];
            for line in lines {
                self.add_log(line);
            }
        }
    }

    fn handle_command(&mut self) {
        let command = self.input.trim().to_lowercase();
        self.add_log(format!("> {}", command));

        if self.game_over {
            self.add_log("The game is over. Type 'quit' to exit.");
            self.input.clear();
            return;
        }

        let parts: Vec<&str> = command.split_whitespace().collect();
        if parts.is_empty() {
            self.add_log("Please enter a command.");
            self.input.clear();
            return;
        }

        match parts[0] {
            "quit" | "exit" => self.game_over = true,
            "help" => self.add_log(
                "Commands: look, go <direction>, take <item>, drop <item>, inventory, quit",
            ),
            "look" | "l" => self.describe_current_room(),
            "inventory" | "inv" | "i" => {
                if self.inventory.is_empty() {
                    self.add_log("Your inventory is empty.");
                } else {
                    self.add_log(format!("Inventory: {}", self.inventory.join(", ")));
                }
            }
            "go" | "move" => {
                if let Some(direction) = parts.get(1) {
                    self.move_player(direction);
                } else {
                    self.add_log("Go where? Try 'go north'.");
                }
            }
            "take" | "get" => {
                let item = parts[1..].join(" ");
                if item.is_empty() {
                    self.add_log("Take what? Specify an item.");
                } else if let Some(room) = self.world.get_mut(&self.player_room) {
                    if let Some(index) = room.items.iter().position(|held| held == &item) {
                        let item = room.items.remove(index);
                        self.inventory.push(item.clone());
                        self.add_log(format!("You picked up the {}.", item));
                    } else {
                        self.add_log(format!("You don't see a {} here.", item));
                    }
                }
            }
            "drop" => {
                let item = parts[1..].join(" ");
                if item.is_empty() {
                    self.add_log("Drop what? Specify an item.");
                } else if let Some(index) = self.inventory.iter().position(|held| held == &item) {
                    let item = self.inventory.remove(index);
                    if let Some(room) = self.world.get_mut(&self.player_room) {
                        room.items.push(item.clone());
                    }
                    self.add_log(format!("You dropped the {}.", item));
                } else {
                    self.add_log(format!("You aren't carrying a {}.", item));
                }
            }
            _ => self.add_log(format!("Unknown command: '{}'. Try 'help'.", command)),
        }

        self.input.clear();
    }

    fn move_player(&mut self, direction: &str) {
        let next_room = self
            .world
            .get(&self.player_room)
            .and_then(|room| room.exits.iter().find(|(exit, _)| *exit == direction))
            .map(|(_, room)| *room);

        if let Some(room) = next_room {
            self.player_room = room;
            self.describe_current_room();
        } else {
            self.add_log(format!("You cannot go {} from here.", direction));
        }
    }
}

fn ui(frame: &mut Frame, app: &App) {
    let chunks = Layout::vertical([Constraint::Percentage(80), Constraint::Percentage(20)])
        .split(frame.size());

    let log_items: Vec<ListItem> = app
        .logs
        .iter()
        .rev()
        .take(chunks[0].height as usize)
        .map(|message| ListItem::new(message.as_str()).style(Style::default().fg(Color::LightCyan)))
        .collect();

    let log_list = List::new(log_items)
        .block(Block::default().borders(Borders::ALL).title("Game Log"))
        .style(Style::default().fg(Color::White))
        .direction(ratatui::widgets::ListDirection::BottomToTop);

    frame.render_widget(log_list, chunks[0]);

    let bottom_chunks = Layout::vertical([
        Constraint::Length(1),
        Constraint::Length(1),
        Constraint::Min(0),
    ])
    .split(chunks[1]);

    let room_name = app
        .world
        .get(&app.player_room)
        .map(|room| room.name)
        .unwrap_or("Unknown");
    let status_text = format!(
        " [ Room: {} ] | [ Status: {} ]",
        room_name,
        if app.game_over {
            "GAME OVER"
        } else {
            "Playing"
        }
    );
    let status_paragraph =
        Paragraph::new(status_text).style(Style::default().bg(Color::DarkGray).fg(Color::Yellow));
    frame.render_widget(status_paragraph, bottom_chunks[0]);

    let input_prompt = Line::from(vec![
        " Command: ".bold().fg(Color::Green),
        app.input.clone().fg(Color::White),
    ]);
    let input_paragraph = Paragraph::new(input_prompt)
        .block(Block::default())
        .style(Style::default().bg(Color::Black));
    frame.render_widget(input_paragraph, bottom_chunks[1]);

    if !app.game_over {
        let cursor_x = bottom_chunks[1].x + 10 + app.input.len() as u16;
        let cursor_y = bottom_chunks[1].y;
        frame.set_cursor(cursor_x, cursor_y);
    }
}

fn run_app(terminal: &mut Terminal<CrosstermBackend<io::Stdout>>, mut app: App) -> Result<()> {
    loop {
        terminal.draw(|frame| ui(frame, &app))?;

        if !event::poll(Duration::from_millis(50))? {
            continue;
        }
        if let Event::Key(key) = event::read()? {
            if key.kind == KeyEventKind::Press {
                match key.code {
                    KeyCode::Enter if !app.input.is_empty() => {
                        app.handle_command();
                        if app.game_over {
                            return Ok(());
                        }
                    }
                    KeyCode::Char(c) if app.input.len() < 100 => app.input.push(c),
                    KeyCode::Backspace => {
                        app.input.pop();
                    }
                    KeyCode::Esc => return Ok(()),
                    _ => {}
                }
            }
        }
    }
}

fn setup_terminal() -> Result<Terminal<CrosstermBackend<io::Stdout>>> {
    enable_raw_mode()?;
    stdout().execute(crossterm::terminal::EnterAlternateScreen)?;
    Ok(Terminal::new(CrosstermBackend::new(stdout()))?)
}

fn restore_terminal(mut terminal: Terminal<CrosstermBackend<io::Stdout>>) -> Result<()> {
    disable_raw_mode()?;
    terminal
        .backend_mut()
        .execute(crossterm::terminal::LeaveAlternateScreen)?;
    terminal.show_cursor()?;
    Ok(())
}

fn main() -> Result<()> {
    let mut terminal = setup_terminal()?;
    let result = run_app(&mut terminal, App::new());
    restore_terminal(terminal)?;

    result
}
