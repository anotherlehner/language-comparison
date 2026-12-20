package main

import (
	"fmt"
	"strings"

	"github.com/charmbracelet/lipgloss"
)

// --- Game specific models and functions ---

type Location struct {
	Name        string            `json:"name"`
	Description string            `json:"description"`
	Exits       map[string]string `json:"exits"`
	Items       map[string]bool   `json:"items"`
}

type gamestate struct {
	world           map[string]Location // Now populated from JSON
	inventory       map[string]bool
	currentLocation string
}

func NewGameState() gamestate {
	return gamestate{
		inventory:       make(map[string]bool),
		currentLocation: "starting_chamber", // Initial room key
	}
}

func (g *gamestate) handleGoCommand(m *model, args []string) {
	if len(args) == 0 {
		m.appendToLog("Go where? Specify a direction (e.g., north, south, east, west).")
		return
	}

	direction := args[0]
	currentLoc := g.world[g.currentLocation]

	if nextKey, ok := currentLoc.Exits[direction]; ok {
		// Handle locked doors before moving
		if nextKey == "treasure_room_locked" {
			m.appendToLog("The iron-bound door is locked.")
			return
		}

		g.currentLocation = nextKey
		m.appendToLog(g.getLocationDescription())
	} else {
		m.appendToLog(fmt.Sprintf("You cannot go %s from here.", direction))
	}
}

func (g *gamestate) handleLookCommand(m *model, args []string) {
	if len(args) == 0 {
		m.appendToLog(g.getLocationDescription())
		return
	}

	// Simple 'look at [item]' implementation
	if len(args) > 1 && args[0] == "at" {
		item := strings.Join(args[1:], " ")
		m.appendToLog(fmt.Sprintf("You examine the %s closely. It seems to be ordinary.", item))
		return
	}

	m.appendToLog("I didn't understand what you wanted to look at.")
}

func (g *gamestate) handleTakeCommand(m *model, args []string) {
	if len(args) == 0 {
		m.appendToLog("Take what? Specify an item.")
		return
	}

	item := strings.Join(args, " ")
	currentLoc := g.world[g.currentLocation]

	if exists, ok := currentLoc.Items[item]; ok && exists {
		// Remove item from location and add to inventory
		delete(currentLoc.Items, item)

		// IMPORTANT: Since Location is a struct, we need to save the change back
		// to the map, or the item won't actually be removed from the room.
		g.world[g.currentLocation] = currentLoc

		g.inventory[item] = true

		m.appendToLog(fmt.Sprintf("You take the **%s** and place it in your bag.", item))
	} else {
		m.appendToLog(fmt.Sprintf("I don't see any **%s** here.", item))
	}
}

func (g *gamestate) handleInventoryCommand(m *model) {
	if len(g.inventory) == 0 {
		m.appendToLog("Your inventory is empty.")
		return
	}

	items := make([]string, 0, len(g.inventory))
	for item := range g.inventory {
		items = append(items, item)
	}
	m.appendToLog("--- Your Inventory ---\n" + strings.Join(items, ", "))
}

func (g *gamestate) handleUseCommand(m *model, args []string) {
	if len(args) == 0 {
		m.appendToLog("Use what? Specify an item and optionally a target.")
		return
	}

	item := args[0]
	target := ""
	if len(args) > 2 && args[1] == "on" {
		target = strings.Join(args[2:], " ")
	}

	if _, ok := g.inventory[item]; !ok {
		m.appendToLog(fmt.Sprintf("You don't have a **%s** to use.", item))
		return
	}

	// Specific unlock logic
	if item == "key" && g.currentLocation == "dark_hallway" && target == "keyhole" {
		// Unlock the door
		loc := g.world["dark_hallway"]
		if loc.Exits["east"] == "treasure_room_locked" {
			loc.Exits["east"] = "treasure_room_unlocked"
			g.world["dark_hallway"] = loc // Save updated location back to map
			m.appendToLog("The key slides perfectly into the keyhole. With a heavy *CLUNK*, the door unlocks, revealing a path to the east.")
			return
		}
	}

	m.appendToLog(fmt.Sprintf("You try to use the **%s**, but nothing happens.", item))
}

func (g *gamestate) getLocationDescription() string {
	loc := g.world[g.currentLocation]

	// Location Name
	output := lipgloss.NewStyle().Bold(true).Foreground(lipgloss.Color("#e9c46a")).Render(loc.Name) + "\n"
	output += "---" + "\n"
	// Description
	output += loc.Description + "\n\n"

	// Exits
	exits := []string{}
	for dir := range loc.Exits {
		exits = append(exits, dir)
	}
	output += lipgloss.NewStyle().Foreground(lipgloss.Color("#2a9d8f")).Render(fmt.Sprintf("Exits: %s", strings.Join(exits, ", "))) + "\n"

	// Items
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
