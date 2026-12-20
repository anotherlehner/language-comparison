package main

import (
	"bufio"
	"bytes"
	"encoding/json"
	"fmt"
	"os"
	"slices"
	"strings"
	"unicode"
)

const rule = "--------------------------------------------------"

// Exit is one direction and its destination; Exits keeps the JSON order.
type Exit struct{ Direction, Destination string }

type Exits []Exit

func (e *Exits) UnmarshalJSON(b []byte) error {
	d := json.NewDecoder(bytes.NewReader(b))
	if _, err := d.Token(); err != nil {
		return err
	}
	for d.More() {
		key, err := d.Token()
		if err != nil {
			return err
		}
		var destination string
		if err = d.Decode(&destination); err != nil {
			return err
		}
		*e = append(*e, Exit{key.(string), destination})
	}
	_, err := d.Token()
	return err
}

func (e Exits) get(direction string) (string, bool) {
	for _, exit := range e {
		if exit.Direction == direction {
			return exit.Destination, true
		}
	}
	return "", false
}

func (e *Exits) set(direction, destination string) {
	for i := range *e {
		if (*e)[i].Direction == direction {
			(*e)[i].Destination = destination
			return
		}
	}
	*e = append(*e, Exit{direction, destination})
}

func (e Exits) directions() []string {
	names := make([]string, len(e))
	for i, exit := range e {
		names[i] = exit.Direction
	}
	return names
}

type Room struct {
	Description string
	Exits       Exits
	Items       []string
}

type Game struct {
	Start     string
	Treasure  string `json:"treasure_room"`
	Rooms     map[string]*Room
	Messages  map[string]string
	current   string
	inventory []string
	active    bool
}

func (g *Game) say(key, value string) {
	fmt.Println(strings.ReplaceAll(g.Messages[key], "{}", value))
}

func (g *Game) room() *Room {
	return g.Rooms[g.current]
}

func (g *Game) carrying(items ...string) bool {
	for _, item := range items {
		if !slices.Contains(g.inventory, item) {
			return false
		}
	}
	return true
}

func (g *Game) status() {
	room := g.room()
	fmt.Println(rule)
	g.say("location", g.current)
	fmt.Println(room.Description)
	if len(room.Exits) > 0 {
		g.say("exits", strings.Join(room.Exits.directions(), ", "))
	}
	if len(room.Items) > 0 {
		g.say("items", strings.Join(room.Items, ", "))
	}
	fmt.Println(rule)
}

func (g *Game) showInventory() {
	if len(g.inventory) == 0 {
		g.say("inventory_empty", "")
		return
	}
	g.say("inventory", strings.Join(g.inventory, ", "))
}

func (g *Game) arrive(place string) {
	g.current = place
	if place == g.Treasure {
		g.say("game_over", "")
		g.say("win", "")
		g.active = false
	}
}

func (g *Game) chestOpenable() bool {
	_, opened := g.room().Exits.get("Treasure Chamber")
	return g.current == "Storage Room" && g.carrying("Machete", "Old Key") && !opened
}

func (g *Game) goTo(direction string) {
	exits := &g.room().Exits
	switch destination, found := exits.get(direction); {
	case g.current == "Entrance Hall" && direction == "east":
		if !g.carrying("Old Key") {
			g.say("door_sealed", "")
			return
		}
		g.say("door_opens", "")
		exits.set("east", "Storage Room")
		g.current = "Storage Room"
	case g.chestOpenable():
		g.say("chest_opens", "")
		exits.set("east", "Treasure Chamber")
		if direction == "east" {
			g.arrive("Treasure Chamber")
		} else {
			g.say("path_open", "")
		}
	case found:
		g.arrive(destination)
	default:
		g.say("cannot_go", direction)
	}
}

func (g *Game) transfer(dropping bool, name string) {
	item := title(name)
	source, destination := &g.room().Items, &g.inventory
	if dropping {
		source, destination = destination, source
	}
	i := slices.Index(*source, item)
	if i < 0 {
		g.say(choose(dropping, "not_carrying", "no_item"), item)
		return
	}
	*source = slices.Delete(*source, i, i+1)
	*destination = append(*destination, item)
	g.say(choose(dropping, "dropped", "picked_up"), item)
}

func (g *Game) handle(command string) {
	words := strings.Fields(strings.ToLower(command))
	if len(words) == 0 {
		return
	}
	argument := strings.Join(words[1:], " ")
	switch words[0] {
	case "quit", "exit":
		g.say("quit", "")
		g.active = false
	case "look":
		g.status()
	case "help":
		g.say("help", "")
	case "inventory", "i":
		g.showInventory()
	case "go":
		if argument == "" {
			g.say("go_where", "")
		} else {
			g.goTo(words[1])
		}
	case "get", "take", "drop":
		dropping := words[0] == "drop"
		if argument == "" {
			g.say(choose(dropping, "drop_what", "get_what"), "")
		} else {
			g.transfer(dropping, argument)
		}
	default:
		g.say("unknown", command)
	}
}

func (g *Game) run() {
	g.say("welcome", "")
	g.say("goal", "")
	input := bufio.NewReader(os.Stdin)
	for g.active && g.current != g.Treasure {
		g.status()
		fmt.Print(g.Messages["prompt"])
		line, err := input.ReadString('\n')
		if err != nil && line == "" {
			break
		}
		g.handle(strings.TrimSpace(line))
	}
}

func choose(condition bool, ifTrue, ifFalse string) string {
	if condition {
		return ifTrue
	}
	return ifFalse
}

func title(s string) string {
	wordStart := true
	return strings.Map(func(r rune) rune {
		if !unicode.IsLetter(r) {
			wordStart = true
			return r
		}
		if wordStart {
			wordStart = false
			return unicode.ToTitle(r)
		}
		return unicode.ToLower(r)
	}, s)
}

func main() {
	raw, err := os.ReadFile("data.json")
	if err != nil {
		panic(err)
	}
	game := Game{inventory: []string{}, active: true}
	if err = json.Unmarshal(raw, &game); err != nil {
		panic(err)
	}
	game.current = game.Start
	game.run()
}
