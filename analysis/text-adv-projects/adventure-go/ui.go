package main

import (
	"encoding/json"
	"fmt"
	"os"
	"strings"
	"time"

	"github.com/charmbracelet/bubbles/textinput"
	"github.com/charmbracelet/bubbles/viewport"
	tea "github.com/charmbracelet/bubbletea"
	"github.com/charmbracelet/lipgloss"
)

// --- TUI Model and Constants ---

type model struct {
	textInput           textinput.Model
	viewport            viewport.Model
	logContent          []string
	width               int
	height              int
	logStyle            lipgloss.Style
	inputContainerStyle lipgloss.Style
	shouldQuit          bool
	isPaused            bool
	gameState           gamestate
}

type tickMsg time.Time // tickMsg is sent periodically to update the clock

const maxLogLines = 200 // Prevent the log from getting excessively long
const roomsFile = "rooms.json"

// NewModel sets up the initial game state and Bubble Tea model.
func NewModel() model {
	ti := textinput.New()
	ti.Placeholder = "Type command (e.g., 'go north', 'look', 'take sword')..."
	ti.Focus()
	ti.CharLimit = 150
	ti.Width = 80
	ti.Prompt = "> "

	vp := viewport.New(0, 0) // Will be sized correctly in the first WindowSizeMsg
	vp.YPosition = 0
	vp.SetContent("Welcome to the Go TUI Adventure Game!\n\n")

	m := model{
		textInput:  ti,
		viewport:   vp,
		logContent: []string{},
		logStyle: lipgloss.NewStyle().
			Padding(1, 2).
			Border(lipgloss.NormalBorder(), false, false, false, true).
			BorderForeground(lipgloss.Color("#5d4037")), // Brown border
		inputContainerStyle: lipgloss.NewStyle().
			Padding(1, 2).
			Border(lipgloss.NormalBorder(), true, false, false, false).
			BorderForeground(lipgloss.Color("#2a9d8f")), // Teal border
		shouldQuit: false, // Initialize quit signal
		isPaused:   false, // Clock starts running
		gameState:  NewGameState(),
	}

	m.loadWorldFromJSON()                               // Load the world data here!
	m.appendToLog(m.gameState.getLocationDescription()) // Show initial location description

	return m
}

// tickCmd returns a command that sends a tickMsg after a 1-second delay.
func tickCmd() tea.Cmd {
	return tea.Tick(time.Second, func(t time.Time) tea.Msg {
		return tickMsg(t)
	})
}

// loadWorldFromJSON reads the game map data from the external JSON file.
func (m *model) loadWorldFromJSON() {
	data, err := os.ReadFile(roomsFile)
	if err != nil {
		fmt.Printf("Error reading %s: %v\n", roomsFile, err)
		os.Exit(1)
	}

	var worldMap map[string]Location
	if err := json.Unmarshal(data, &worldMap); err != nil {
		fmt.Printf("Error unmarshalling JSON from %s: %v\n", roomsFile, err)
		os.Exit(1)
	}

	m.gameState.world = worldMap
}

// processCommand handles user input and updates the log/state. It now returns a tea.Cmd
// if an action like 'resume' requires scheduling a new event.
func (m *model) processCommand(input string) tea.Cmd {
	input = strings.ToLower(strings.TrimSpace(input))
	if input == "" {
		return nil
	}

	m.appendToLog("> " + input) // Add the command itself to the log

	parts := strings.Fields(input)
	if len(parts) == 0 {
		m.appendToLog("I didn't understand that command.")
		return nil
	}

	command := parts[0]

	switch command {
	case "go", "walk", "move":
		m.gameState.handleGoCommand(m, parts[1:])
	case "look", "l":
		m.gameState.handleLookCommand(m, parts[1:])
	case "take", "get":
		m.gameState.handleTakeCommand(m, parts[1:])
	case "inventory", "i":
		m.gameState.handleInventoryCommand(m)
	case "use":
		m.gameState.handleUseCommand(m, parts[1:])
	case "pause":
		if !m.isPaused {
			m.isPaused = true
			m.appendToLog("Game clock paused.")
		} else {
			m.appendToLog("Game clock is already paused.")
		}
		return nil
	case "resume":
		if m.isPaused {
			m.isPaused = false
			m.appendToLog("Game clock resumed.")
			return tickCmd()
		} else {
			m.appendToLog("Game clock is already running.")
		}
		return nil
	case "quit", "exit":
		m.appendToLog("Exiting game. Goodbye!")
		m.shouldQuit = true
		return nil
	default:
		m.appendToLog("Unknown command. Try 'go [direction]', 'look', 'take [item]', 'inventory', 'pause', or 'resume'.")
		return nil
	}
	return nil
}

func (m *model) appendToLog(message string) {
	// Simple formatting for the current location name
	if len(m.logContent) > 0 && strings.HasPrefix(m.logContent[len(m.logContent)-1], "---") {
		// Do not add location description immediately after location name
	} else if message != "" && !strings.HasPrefix(message, ">") && !strings.HasPrefix(message, "Current Time:") {
		m.logContent = append(m.logContent, "")
	}

	// Split message by lines to handle multi-line descriptions nicely
	lines := strings.Split(message, "\n")
	m.logContent = append(m.logContent, lines...)

	// Truncate log if it exceeds max lines
	if len(m.logContent) > maxLogLines {
		m.logContent = m.logContent[len(m.logContent)-maxLogLines:]
	}

	// Update the viewport content and force scroll to bottom
	content := strings.Join(m.logContent, "\n")
	m.viewport.SetContent(content)
	m.viewport.GotoBottom()
}

func (m model) Init() tea.Cmd {
	return tea.Batch(textinput.Blink, tickCmd())
}

func (m model) Update(msg tea.Msg) (tea.Model, tea.Cmd) {
	var (
		cmd  tea.Cmd
		cmds []tea.Cmd
	)

	switch msg := msg.(type) {
	case tickMsg:
		// If the app is set to quit or paused, don't process the tick or schedule a new one.
		if m.shouldQuit {
			return m, tea.Quit
		}
		if m.isPaused {
			return m, nil
		}

		// Log the current time and schedule the next tick
		m.appendToLog(lipgloss.NewStyle().Foreground(lipgloss.Color("#f4a261")).Render(
			fmt.Sprintf("Current Time: %s", time.Time(msg).Format("15:04:05"))))

		return m, tickCmd() // Schedule the next tick

	case tea.KeyMsg:
		switch msg.Type {
		case tea.KeyEnter:
			cmd = m.processCommand(m.textInput.Value())
			cmds = append(cmds, cmd)

			if m.shouldQuit {
				return m, tea.Quit
			}

			m.textInput.SetValue("")
			m.textInput.Focus()

			return m, tea.Batch(cmds...)

		case tea.KeyCtrlC, tea.KeyEsc:
			return m, tea.Quit
		}

		keyStr := msg.String()
		if keyStr == "pgup" || keyStr == "pgdown" || keyStr == "up" || keyStr == "down" {
			// Pass these scrolling keys to the viewport
			m.viewport, cmd = m.viewport.Update(msg)
			cmds = append(cmds, cmd)
		}

	case tea.WindowSizeMsg:
		m.width = msg.Width
		m.height = msg.Height

		// 1. Calculate Pane Dimensions
		logHeight := int(float64(m.height) * 0.80)
		if logHeight < 1 {
			logHeight = 1
		}

		// 2. Resize input box
		m.textInput.Width = m.width - 4

		// 3. Resize and update viewport
		m.viewport.Width = m.width - 4    // Account for padding/border on logStyle
		m.viewport.Height = logHeight - 2 // Account for padding/border on logStyle
		m.viewport.YPosition = 0

		// Re-flow the content on resize
		content := strings.Join(m.logContent, "\n")
		m.viewport.SetContent(content)
		m.viewport.GotoBottom() // Stay at the bottom of the log when resizing

		return m, nil
	}

	m.textInput, cmd = m.textInput.Update(msg)
	cmds = append(cmds, cmd)

	return m, tea.Batch(cmds...)
}

func (m model) View() string {
	// --- 1. Calculate Pane Dimensions ---
	logHeight := int(float64(m.height) * 0.80)
	inputHeight := m.height - logHeight

	if logHeight < 1 {
		logHeight = 1
	}
	if inputHeight < 3 {
		inputHeight = 3
	}

	// Ensure viewport size is correct before rendering (for initial View call)
	m.viewport.Width = m.width - 4
	m.viewport.Height = logHeight - 2

	// --- 2. Render Log Content (using viewport) ---
	logView := m.logStyle.
		Height(logHeight).
		MaxHeight(logHeight).
		Width(m.width).
		MaxWidth(m.width).
		Render(m.viewport.View()) // Render the viewport contents

	// --- 3. Render Input Content ---
	inputView := m.inputContainerStyle.
		Height(inputHeight - 1). // Account for border
		MaxHeight(inputHeight - 1).
		Width(m.width).
		MaxWidth(m.width).
		Render(m.textInput.View())

	// --- 4. Join Panes Vertically ---
	return lipgloss.JoinVertical(lipgloss.Top, logView, inputView)
}
