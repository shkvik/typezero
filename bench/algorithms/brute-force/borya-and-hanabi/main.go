package main

import (
	"algorithms/shared"
	"fmt"
	"math/bits"
	"strings"
)

func shown(mask, hint int) int {
	if mask>>hint&1 == 1 {
		return hint
	}

	return -1
}

func main() {
	shared.ReadInt()
	cards := map[string]bool{}

	for _, card := range shared.ReadWords() {
		cards[card] = true
	}

	best := 10

	for mask := range 1024 {
		seen := map[[2]int]bool{}

		for card := range cards {
			color := strings.Index("RGBYW", card[:1])
			value := 5 + strings.Index("12345", card[1:])
			seen[[2]int{shown(mask, color), shown(mask, value)}] = true
		}
		if len(seen) == len(cards) {
			best = min(best, bits.OnesCount(uint(mask)))
		}
	}

	fmt.Println(best)
}
