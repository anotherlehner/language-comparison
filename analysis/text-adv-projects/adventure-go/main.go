package main

import (
	"fmt"
	"os"

	tea "github.com/charmbracelet/bubbletea"
)

// --- Main adventure entry point, create the UI and start running ---

func main() {
	p := tea.NewProgram(NewModel(), tea.WithAltScreen())
	if _, err := p.Run(); err != nil {
		fmt.Printf("could not start TUI: %v\n", err)
		os.Exit(1)
	}
}
