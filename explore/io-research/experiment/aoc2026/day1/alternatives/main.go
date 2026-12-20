package main

import (
	"bufio"
	"fmt"
	"os"
	"sort"
	"strconv"
)

type entry struct {
	id    int64
	count int
}

func main() {
	counts := make(map[int64]int)
	scanner := bufio.NewScanner(os.Stdin)
	for scanner.Scan() {
		id, err := strconv.ParseInt(scanner.Text(), 10, 64)
		if err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(1)
		}
		counts[id]++
	}
	if err := scanner.Err(); err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}

	ranked := make([]entry, 0, len(counts))
	for id, count := range counts {
		ranked = append(ranked, entry{id, count})
	}
	sort.Slice(ranked, func(i, j int) bool { return ranked[i].count > ranked[j].count })

	product := int64(1)
	for _, item := range ranked[:3] {
		product *= item.id
	}
	fmt.Println(product)
}
