package main

import (
	"fmt"
	"os"
	"sort"
)

func main() {
	currentDir, err := os.Getwd()
	if err != nil {
		fmt.Printf("ERROR: Could not get current directory: %v\n", err)
		return
	}

	fmt.Printf("--- Listing contents of: %s ---\n", currentDir)

	entries, err := os.ReadDir(currentDir)
	if err != nil {
		fmt.Printf("ERROR: Failed to read directory contents: %v\n", err)
		return
	}

	var filenames []string
	for _, entry := range entries {
		filenames = append(filenames, entry.Name())
	}

	sort.Strings(filenames)

	for _, name := range filenames {
		fmt.Println(name)
	}

	fmt.Println("------------------------------------")
}