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
use serde::{Deserialize, Serialize};
use std::{
    collections::HashMap,
    fs,
    io::{self, stdout},
    time::{Duration, Instant},
};

use chrono::Local;

#[derive(Debug, Clone, Deserialize, Serialize)]
struct Room {
    room_id: String,
    description: String,
    items: Vec<String>,
    exits: HashMap<String, String>,
}

struct App {
    logs: Vec<String>,
    input: String,
    player_room_id: String,
    rooms: HashMap<String, Room>,
    game_over: bool,
    last_tick: Instant,
    is_paused: bool,
    inventory: Vec<String>, // New: Player's inventory
}

impl App {
    fn new() -> Result<Self> {
        let rooms_data = fs::read_to_string("rooms.json")
            .map_err(|e| anyhow::anyhow!("Could not read rooms.json: {}. Please ensure the file exists and is accessible.", e))?;

        let room_list: Vec<Room> = serde_json::from_str(&rooms_data)
            .map_err(|e| anyhow::anyhow!("Could not parse rooms.json: {}", e))?;

        let rooms: HashMap<String, Room> = room_list
            .into_iter()
            .map(|room| (room.room_id.clone(), room))
            .collect();

        let initial_room_id = "entrance".to_string();
        if !rooms.contains_key(&initial_room_id) {
            return Err(anyhow::anyhow!("'entrance' room ID missing from rooms.json."));
        }

        let mut app = App {
            logs: vec![],
            input: String::new(),
            player_room_id: initial_room_id,
            rooms,
            game_over: false,
            last_tick: Instant::now(),
            is_paused: false,
            inventory: Vec::new(), // Initialize empty inventory
        };

        app.add_log("Welcome to the Minimal Ratatui Adventure (JSON Map Loaded)!");
        app.add_log("Type 'help (h)' for commands, or 'quit (q)' to exit.");
        app.cmd_look();
        Ok(app)
    }

    fn get_current_room(&self) -> Option<&Room> {
        self.rooms.get(&self.player_room_id)
    }
    
    // Mutable version of getting the current room (needed to modify room items)
    fn get_current_room_mut(&mut self) -> Option<&mut Room> {
        self.rooms.get_mut(&self.player_room_id)
    }

    fn add_log(&mut self, message: impl Into<String>) {
        if self.logs.len() > 100 {
            self.logs.remove(0);
        }
        self.logs.push(message.into());
    }

    fn on_tick(&mut self) {
        if self.is_paused {
            return;
        }
        
        let now = Local::now();
        let time_str = now.format("%H:%M:%S").to_string();
        self.add_log(format!("[{}] Ticker: Time is still ticking...", time_str).fg(Color::Gray).to_string());
    }

    // --- Command Implementations (Refactored) ---

    fn cmd_quit(&mut self) {
        self.game_over = true;
    }

    fn cmd_help(&mut self) {
        // Updated help text to show abbreviations
        self.add_log("Available commands: 'look (l)', 'go (g) <direction>', 'take (t) <item>', 'inventory (i)', 'quit (q)', 'pause (p)', 'resume (r)'");
    }

    fn cmd_pause(&mut self) {
        if !self.is_paused {
            self.is_paused = true;
            self.add_log("Game paused. The ticking clock has stopped.".fg(Color::Yellow).to_string());
        } else {
            self.add_log("The game is already paused.".fg(Color::Yellow).to_string());
        }
    }

    fn cmd_resume(&mut self) {
        if self.is_paused {
            self.is_paused = false;
            self.add_log("Game resumed. The ticking clock is running again.".fg(Color::Yellow).to_string());
            self.last_tick = Instant::now();
        } else {
            self.add_log("The game is not paused.".fg(Color::Yellow).to_string());
        }
    }

    fn cmd_look(&mut self) {
        let mut messages = Vec::new();
        if let Some(room) = self.get_current_room() {
            messages.push(room.description.clone().fg(Color::LightGreen).to_string());
            
            if !room.items.is_empty() {
                messages.push(format!("You see the following items: {}", room.items.join(", ")).fg(Color::Green).to_string());
            } else {
                messages.push("The room appears to be empty of useful items.".to_string().fg(Color::Green).to_string());
            }
            
            if !room.exits.is_empty() {
                let exits_list: Vec<String> = room.exits.keys().cloned().collect();
                messages.push(format!("Available exits: {}", exits_list.join(", ")).fg(Color::Cyan).to_string());
            } else {
                messages.push("There are no visible exits from here.".to_string().fg(Color::Cyan).to_string());
            }
        }
        
        for msg in messages {
            self.add_log(msg);
        }
    }

    fn cmd_inventory(&mut self) {
        if self.inventory.is_empty() {
            self.add_log("Your inventory is empty.".fg(Color::Yellow).to_string());
        } else {
            self.add_log(format!("You are carrying: {}", self.inventory.join(", ")).fg(Color::Yellow).to_string());
        }
    }

    fn cmd_take(&mut self, item_name: &str) {
        // Use the mutable room reference to modify its items
        if let Some(room) = self.get_current_room_mut() {
            if let Some(index) = room.items.iter().position(|i| i.to_lowercase() == item_name.to_lowercase()) {
                
                // 1. Remove the item from the room
                let item = room.items.remove(index);
                
                // 2. Add the item to the player's inventory
                self.inventory.push(item.clone());
                
                self.add_log(format!("You took the {} and added it to your inventory.", item).fg(Color::Green).to_string());
            } else {
                self.add_log(format!("I don't see the {} here.", item_name).fg(Color::Red).to_string());
            }
        } else {
            // Should not happen if game is initialized correctly, but good for safety
            self.add_log("Error: Could not access current room data.".fg(Color::Red).to_string());
        }
    }

    fn handle_command(&mut self) {
        let command = self.input.trim().to_lowercase();
        
        // Clear input buffer immediately after processing command string for log,
        // ensuring input field is emptied regardless of early returns below.
        self.input.clear(); 

        self.add_log(format!("> {}", command).fg(Color::Yellow).to_string());

        if self.game_over {
            self.add_log("The game is over. The app will exit shortly.");
            return;
        }

        let parts: Vec<&str> = command.split_whitespace().collect();

        if parts.is_empty() {
            self.add_log("Please enter a command.");
            return;
        }

        // Refactored match block to accept single-letter abbreviations
        match parts[0] {
            "quit" | "q" => self.cmd_quit(),
            "help" | "h" => self.cmd_help(),
            "pause" | "p" => self.cmd_pause(),
            "resume" | "r" => self.cmd_resume(),
            "look" | "l" => self.cmd_look(),
            "inventory" | "i" => self.cmd_inventory(),
            "go" | "g" => {
                if parts.len() < 2 {
                    self.add_log("Go where? Try 'go north', 'go south', etc.");
                    return;
                }
                self.move_player(parts[1]);
            }
            "take" | "t" => {
                if parts.len() < 2 {
                    self.add_log("Take what? Try 'take <item name>'.");
                    return;
                }
                // Join the rest of the parts back into an item name for multi-word items
                let item_name = parts[1..].join(" "); 
                self.cmd_take(&item_name);
            }
            _ => self.add_log(format!("Unknown command: '{}'. Try 'help (h)'.", command)),
        }
    }

    fn move_player(&mut self, direction: &str) {
        if direction.to_lowercase() == "exit" && self.rooms.contains_key("exit") {
             self.player_room_id = "exit".to_string();
             self.add_log("You successfully used the hidden exit command!");
             self.add_log("--- VICTORY! ---");
             self.game_over = true;
             return;
        }

        let mut new_room_id: Option<String> = None;
        let mut log_message: Option<String> = None;

        if let Some(room) = self.get_current_room() {
            if let Some(next_room_id) = room.exits.get(direction) {
                if self.rooms.contains_key(next_room_id) {
                    new_room_id = Some(next_room_id.clone());
                    log_message = Some(format!("Moving {}...", direction));
                } else {
                    log_message = Some(format!("Error: Destination room '{}' not found in map configuration.", next_room_id));
                }
            } else {
                log_message = Some(format!("You cannot go {} from here.", direction));
            }
        } 

        if let Some(new_id) = new_room_id {
            if let Some(msg) = log_message {
                self.add_log(msg);
            }
            self.player_room_id = new_id;
            
            // Call cmd_look() instead of just logging the description
            self.cmd_look();
        } else if let Some(msg) = log_message {
            self.add_log(msg);
        }
    }
}

fn ui(frame: &mut Frame, app: &mut App) {
    let chunks = Layout::vertical([
        Constraint::Percentage(80),
        Constraint::Percentage(20),
    ])
    .split(frame.size());

    let log_items: Vec<ListItem> = app.logs.iter().rev().take(chunks[0].height as usize).map(|m| {
        ListItem::new(Line::from(m.clone()))
            .style(Style::default().fg(Color::LightCyan)) 
    }).collect();

    let log_list = List::new(log_items)
        .block(Block::default().borders(Borders::ALL).title("Game Log (80%)"))
        .style(Style::default().fg(Color::White))
        .direction(ratatui::widgets::ListDirection::BottomToTop);

    frame.render_widget(log_list, chunks[0]);

    let bottom_chunks = Layout::vertical([
        Constraint::Length(1),
        Constraint::Length(1),
        Constraint::Min(0),
    ])
    .split(chunks[1]);

    let status_str = if app.game_over { 
        "EXITING".bold().fg(Color::Red).to_string() 
    } else if app.is_paused {
        "PAUSED".bold().fg(Color::Yellow).to_string()
    } else { 
        "Playing".bold().fg(Color::Green).to_string() 
    };

    let status_text = format!(" [ Room ID: {} ] | [ Items: {} ] | [ Inventory: {} ] | [ Status: {} ]",
        app.player_room_id,
        app.get_current_room().map_or(0, |r| r.items.len()),
        app.inventory.len(), // Display inventory count
        status_str
    );

    let status_paragraph = Paragraph::new(status_text)
        .style(Style::default().bg(Color::DarkGray).fg(Color::Yellow));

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
    const TICK_RATE: Duration = Duration::from_secs(1);

    // Initial draw to display the UI immediately, before entering the timed event loop.
    terminal.draw(|frame| ui(frame, &mut app))?;

    loop {
        let time_until_tick = TICK_RATE
            .checked_sub(app.last_tick.elapsed())
            .unwrap_or_else(|| Duration::from_secs(0));

        if crossterm::event::poll(time_until_tick)? {
            if let Event::Key(key) = event::read()? {
                if key.kind == KeyEventKind::Press {
                    match key.code {
                        KeyCode::Enter => {
                            if !app.input.is_empty() {
                                app.handle_command();
                            }
                        }
                        KeyCode::Char(c) => {
                            if app.input.len() < 100 {
                                app.input.push(c);
                            }
                        }
                        KeyCode::Backspace => {
                            app.input.pop();
                        }
                        KeyCode::Esc => {
                            app.game_over = true;
                        }
                        _ => {}
                    }
                }
            }
        }

        if app.last_tick.elapsed() >= TICK_RATE {
            app.on_tick();
            app.last_tick = Instant::now();
        }

        terminal.draw(|frame| ui(frame, &mut app))?;

        // Exit immediately if the game_over flag is true (set by 'quit' or ESC)
        if app.game_over {
            break;
        }
    }
    Ok(())
}

fn setup_terminal() -> Result<Terminal<CrosstermBackend<io::Stdout>>> {
    enable_raw_mode()?;
    stdout().execute(crossterm::terminal::EnterAlternateScreen)?;
    let backend = CrosstermBackend::new(stdout());
    let terminal = Terminal::new(backend)?;
    Ok(terminal)
}

fn restore_terminal(mut terminal: Terminal<CrosstermBackend<io::Stdout>>) -> Result<()> {
    disable_raw_mode()?;
    terminal.backend_mut().execute(crossterm::terminal::LeaveAlternateScreen)?;
    terminal.show_cursor()?;
    Ok(())
}

fn main() -> Result<()> {
    let mut terminal = setup_terminal()?;

    let app_result = App::new();

    let result = match app_result {
        Ok(app) => run_app(&mut terminal, app),
        Err(e) => {
             eprintln!("Initialization Error: {:?}", e);
             restore_terminal(terminal)?;
             return Err(e);
        }
    };
    
    restore_terminal(terminal)?;

    if let Err(e) = result {
        eprintln!("Runtime Error: {:?}", e);
    }

    Ok(())
}