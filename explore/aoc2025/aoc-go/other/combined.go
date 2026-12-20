package main

import (
	"errors"
	"fmt"
	"log"
	"os"
	"strconv"
	"strings"
)

type Turn struct {
	DirCode byte
	Num     int
}

func fatal(err error, optionalMsg ...string) {
	if len(optionalMsg) > 0 {
		log.Fatalf("FATAL: %s: %v\n", optionalMsg[0], err)
	} else {
		log.Fatalf("FATAL: %v\n", err)
	}
	os.Exit(1)
}

func assert(condition bool, optionalMsg ...string) {
	if !condition {
		fatal(errors.New("assert condition failed"), optionalMsg...)
	}
}

func assertOk(err error, optionalMsg ...string) {
	if err != nil {
		fatal(err, optionalMsg...)
	}
}

func parseLine(line string) (Turn, error) {
	assert(len(line) >= 2, fmt.Sprintf("input line is too short: %s", line))

	charCode := line[0]
	numString := line[1:]

	assert(charCode == 'L' || charCode == 'R',
		fmt.Sprintf("invalid direction code '%c'. Expected 'L' or 'R' in line: %s", charCode, line))

	num, err := strconv.Atoi(numString)
	assertOk(err, fmt.Sprintf("could not parse number '%s' from line %s", numString, line))

	return Turn{DirCode: charCode, Num: num}, nil
}

func loadFile(filePath string) ([]Turn, error) {
	data, err := os.ReadFile(filePath)
	assertOk(err, fmt.Sprintf("error reading file %s", filePath))

	lines := strings.Split(string(data), "\n")
	var turns []Turn

	for _, line := range lines {
		if len(strings.TrimSpace(line)) == 0 {
			continue
		}

		turn, err := parseLine(line)
		assertOk(err, "error parsing line")

		turns = append(turns, turn)
	}

	return turns, nil
}

func enterCombination(turns []Turn) {
	scale := 50
	passedZero := 0

	for _, turn := range turns {
		fmt.Printf("  Direction: %c, Value: %d\n", turn.DirCode, turn.Num)

		switch turn.DirCode {
		case 'L':
			scale -= turn.Num
			if scale < 0 {
				scale += 100
			}
		case 'R':
			scale += turn.Num
			if scale > 99 {
				scale -= 100
			}
		}

		if scale == 0 {
			passedZero++
		}
	}

	fmt.Printf(" Scale: %d, passed zero: %d times.\n", scale, passedZero)
}

func main() {
	inputFilePath := "input.txt"

	turns, err := loadFile(inputFilePath)
	assertOk(err)

	if len(turns) == 0 {
		fmt.Println("The resulting list is empty.")
	} else {
		enterCombination(turns)
	}
}
