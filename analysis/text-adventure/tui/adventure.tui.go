package main

import (
	"fmt"
	"os"
	"strings"

	"github.com/charmbracelet/bubbles/textinput"
	"github.com/charmbracelet/bubbles/viewport"
	tea "github.com/charmbracelet/bubbletea"
	"github.com/charmbracelet/lipgloss"
)

type Location struct {
	Name        string
	Description string
	Exits       map[string]string
	Items       map[string]bool
}

type model struct {
	textInput           textinput.Model
	viewport            viewport.Model
	logContent          []string
	width               int
	height              int
	currentLocation     string
	inventory           map[string]bool
	world               map[string]Location
	logStyle            lipgloss.Style
	inputContainerStyle lipgloss.Style
}

const maxLogLines = 200

func NewModel() model {
	ti := textinput.New()
	ti.Placeholder = "Type command (e.g., 'go north', 'look', 'take sword')..."
	ti.Focus()
	ti.CharLimit = 150
	ti.Width = 80
	ti.Prompt = "> "

	vp := viewport.New(0, 0)

	m := model{
		textInput:       ti,
		viewport:        vp,
		inventory:       make(map[string]bool),
		currentLocation: "starting_chamber",
		logStyle: lipgloss.NewStyle().
			Padding(1, 2).
			Border(lipgloss.NormalBorder(), false, false, false, true).
			BorderForeground(lipgloss.Color("#5d4037")),
		inputContainerStyle: lipgloss.NewStyle().
			Padding(1, 2).
			Border(lipgloss.NormalBorder(), true, false, false, false).
			BorderForeground(lipgloss.Color("#2a9d8f")),
	}

	m.initializeWorld()
	m.appendToLog(m.getLocationDescription())

	return m
}

func (m *model) initializeWorld() {
	m.world = map[string]Location{
		"starting_chamber": {
			Name:        "Starting Chamber",
			Description: "You awaken in a damp, circular stone chamber. A faint, earthy smell hangs in the air. To the north, a heavy wooden door stands ajar. A rusted **key** lies near your feet.",
			Exits:       map[string]string{"north": "dark_hallway"},
			Items:       map[string]bool{"key": true},
		},
		"dark_hallway": {
			Name:        "Dark Hallway",
			Description: "The hallway is narrow and illuminated only by the faint light filtering from the chamber behind you. You hear a dripping sound. There is a small, unlit **torch** leaning against the wall.",
			Exits:       map[string]string{"south": "starting_chamber", "east": "treasure_room_locked"},
			Items:       map[string]bool{"torch": true},
		},
		"treasure_room_locked": {
			Name:        "Locked Door",
			Description: "A massive, iron-bound door blocks your path. It is clearly locked. There is a small **keyhole**.",
			Exits:       map[string]string{"west": "dark_hallway"},
			Items:       map[string]bool{},
		},
		"treasure_room_unlocked": {
			Name:        "The Treasure Room",
			Description: "The room is dazzling. Piles of gold, jewels, and ancient artifacts shimmer in the dim light. You have found the treasure!",
			Exits:       map[string]string{"west": "dark_hallway"},
			Items:       map[string]bool{},
		},
	}
}

func (m *model) processCommand(input string) tea.Cmd {
	input = strings.ToLower(strings.TrimSpace(input))
	if input == "" {
		return nil
	}

	m.appendToLog("> " + input)
	parts := strings.Fields(input)

	switch args := parts[1:]; parts[0] {
	case "go", "walk", "move":
		m.handleGoCommand(args)
	case "look", "l":
		m.handleLookCommand(args)
	case "take", "get":
		m.handleTakeCommand(args)
	case "drop":
		m.handleDropCommand(args)
	case "inventory", "i":
		m.handleInventoryCommand()
	case "use":
		m.handleUseCommand(args)
	case "quit", "exit":
		m.appendToLog("Exiting game. Goodbye!")
		return tea.Quit
	default:
		m.appendToLog("Unknown command. Try 'go [direction]', 'look', 'take [item]', 'drop [item]', or 'inventory'.")
	}
	return nil
}

func (m *model) appendToLog(message string) {
	if message != "" && !strings.HasPrefix(message, ">") &&
		(len(m.logContent) == 0 || !strings.HasPrefix(m.logContent[len(m.logContent)-1], "---")) {
		m.logContent = append(m.logContent, "")
	}

	m.logContent = append(m.logContent, strings.Split(message, "\n")...)

	if len(m.logContent) > maxLogLines {
		m.logContent = m.logContent[len(m.logContent)-maxLogLines:]
	}

	m.viewport.SetContent(strings.Join(m.logContent, "\n"))
	m.viewport.GotoBottom()
}

func (m *model) handleGoCommand(args []string) {
	if len(args) == 0 {
		m.appendToLog("Go where? Specify a direction (e.g., north, south, east, west).")
		return
	}

	direction := args[0]
	next, ok := m.world[m.currentLocation].Exits[direction]
	if !ok {
		m.appendToLog(fmt.Sprintf("You cannot go %s from here.", direction))
		return
	}
	if next == "treasure_room_locked" {
		m.appendToLog("The iron-bound door is locked.")
		return
	}
	m.currentLocation = next
	m.appendToLog(m.getLocationDescription())
}

func (m *model) handleLookCommand(args []string) {
	if len(args) == 0 {
		m.appendToLog(m.getLocationDescription())
		return
	}

	if len(args) > 1 && args[0] == "at" {
		item := strings.Join(args[1:], " ")
		m.appendToLog(fmt.Sprintf("You examine the %s closely. It seems to be ordinary.", item))
		return
	}

	m.appendToLog("I didn't understand what you wanted to look at.")
}

func (m *model) handleTakeCommand(args []string) {
	if len(args) == 0 {
		m.appendToLog("Take what? Specify an item.")
		return
	}

	item := strings.Join(args, " ")
	items := m.world[m.currentLocation].Items
	if !items[item] {
		m.appendToLog(fmt.Sprintf("I don't see any **%s** here.", item))
		return
	}
	delete(items, item)
	m.inventory[item] = true
	m.appendToLog(fmt.Sprintf("You take the **%s** and place it in your bag.", item))
}

func (m *model) handleDropCommand(args []string) {
	if len(args) == 0 {
		m.appendToLog("Drop what? Specify an item.")
		return
	}
	item := strings.Join(args, " ")
	if !m.inventory[item] {
		m.appendToLog(fmt.Sprintf("You aren't carrying **%s**.", item))
		return
	}
	delete(m.inventory, item)
	m.world[m.currentLocation].Items[item] = true
	m.appendToLog(fmt.Sprintf("You drop the **%s**.", item))
}

func (m *model) handleInventoryCommand() {
	if len(m.inventory) == 0 {
		m.appendToLog("Your inventory is empty.")
		return
	}

	items := make([]string, 0, len(m.inventory))
	for item := range m.inventory {
		items = append(items, item)
	}
	m.appendToLog("--- Your Inventory ---\n" + strings.Join(items, ", "))
}

func (m *model) handleUseCommand(args []string) {
	if len(args) == 0 {
		m.appendToLog("Use what? Specify an item and optionally a target.")
		return
	}

	item := args[0]
	target := ""
	if len(args) > 2 && args[1] == "on" {
		target = strings.Join(args[2:], " ")
	}
	if _, ok := m.inventory[item]; !ok {
		m.appendToLog(fmt.Sprintf("You don't have a **%s** to use.", item))
		return
	}

	if item == "key" && m.currentLocation == "dark_hallway" && target == "keyhole" &&
		m.world["dark_hallway"].Exits["east"] == "treasure_room_locked" {
		m.world["dark_hallway"].Exits["east"] = "treasure_room_unlocked"
		m.appendToLog("The key slides perfectly into the keyhole. With a heavy *CLUNK*, the door unlocks, revealing a path to the east.")
		return
	}

	m.appendToLog(fmt.Sprintf("You try to use the **%s**, but nothing happens.", item))
}

func (m *model) getLocationDescription() string {
	loc := m.world[m.currentLocation]

	output := lipgloss.NewStyle().Bold(true).Foreground(lipgloss.Color("#e9c46a")).Render(loc.Name) + "\n"
	output += "---\n" + loc.Description + "\n\n"

	exits := []string{}
	for dir := range loc.Exits {
		exits = append(exits, dir)
	}
	output += lipgloss.NewStyle().Foreground(lipgloss.Color("#2a9d8f")).Render(fmt.Sprintf("Exits: %s", strings.Join(exits, ", "))) + "\n"

	items := []string{}
	for item, exists := range loc.Items {
		if exists {
			items = append(items, item)
		}
	}
	if len(items) > 0 {
		output += lipgloss.NewStyle().Foreground(lipgloss.Color("#e76f51")).Render(fmt.Sprintf("Items you see: %s", strings.Join(items, ", ")))
	}

	return output
}

func (m model) Init() tea.Cmd {
	return textinput.Blink
}

func (m model) Update(msg tea.Msg) (tea.Model, tea.Cmd) {
	var (
		cmd  tea.Cmd
		cmds []tea.Cmd
	)

	switch msg := msg.(type) {
	case tea.KeyMsg:
		switch msg.Type {
		case tea.KeyEnter:
			cmd := m.processCommand(m.textInput.Value())
			m.textInput.SetValue("")
			m.textInput.Blur()
			m.textInput.Focus()
			return m, cmd

		case tea.KeyCtrlC, tea.KeyEsc:
			return m, tea.Quit
		}

	case tea.WindowSizeMsg:
		m.width = msg.Width
		m.height = msg.Height

		logHeight := int(float64(m.height) * 0.80)
		if logHeight < 1 {
			logHeight = 1
		}

		m.textInput.Width = m.width - 4

		m.viewport.Width = m.width - 4
		m.viewport.Height = logHeight - 2
		m.viewport.YPosition = 0

		m.viewport.SetContent(strings.Join(m.logContent, "\n"))
		m.viewport.GotoBottom()

		return m, nil
	}

	m.viewport, cmd = m.viewport.Update(msg)
	cmds = append(cmds, cmd)

	m.textInput, cmd = m.textInput.Update(msg)
	cmds = append(cmds, cmd)

	return m, tea.Batch(cmds...)
}

func (m model) View() string {
	logHeight := int(float64(m.height) * 0.80)
	inputHeight := m.height - logHeight

	if logHeight < 1 {
		logHeight = 1
	}
	if inputHeight < 3 {
		inputHeight = 3
	}

	m.viewport.Width = m.width - 4
	m.viewport.Height = logHeight - 2

	logView := m.logStyle.
		Height(logHeight).
		MaxHeight(logHeight).
		Width(m.width).
		MaxWidth(m.width).
		Render(m.viewport.View())

	inputView := m.inputContainerStyle.
		Height(inputHeight - 1).
		MaxHeight(inputHeight - 1).
		Width(m.width).
		MaxWidth(m.width).
		Render(m.textInput.View())

	return lipgloss.JoinVertical(lipgloss.Top, logView, inputView)
}

func main() {
	p := tea.NewProgram(NewModel(), tea.WithAltScreen())
	if err := p.Start(); err != nil {
		fmt.Printf("could not start TUI: %v\n", err)
		os.Exit(1)
	}
}
