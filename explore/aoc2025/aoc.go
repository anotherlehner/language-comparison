package main

import (
	"bufio"
	"fmt"
	"os"
	"strconv"
	"strings"
)

type Instruction struct {
	Dir string
	Num int
}

func loadInstructions(filepath string) ([]Instruction, error) {
	file, err := os.Open(filepath)
	if err != nil {
		return nil, fmt.Errorf("failed to open file %s: %w", filepath, err)
	}
	defer file.Close()
	var instructions []Instruction
	scanner := bufio.NewScanner(file)
	lineNumber := 0
	for scanner.Scan() {
		lineNumber++
		line := strings.TrimSpace(scanner.Text())
		dir := line[0:1]
		numStr := line[1:]
		num, err := strconv.Atoi(numStr)
		if err != nil {
			fmt.Printf("Warning: Skipping line %d ('%s') - failed to parse number '%s': %v\n", lineNumber, line, numStr, err)
			continue
		}
		instructions = append(instructions, Instruction{Dir: dir, Num: num})
	}
	if err := scanner.Err(); err != nil {
		return nil, fmt.Errorf("error reading file: %w", err)
	}
	return instructions, nil
}

func main() {
	const filename = "input.txt"
	instructions, err := loadInstructions(filename)
	if err != nil {
		fmt.Printf("Error: %v\n", err)
		os.Exit(1)
	}
	fmt.Printf("Successfully loaded %d instructions from %s:\n\n", len(instructions), filename)
	for _, instr := range instructions {
		fmt.Printf("Direction: %s, Value: %d\n", instr.Dir, instr.Num)
	}
}
