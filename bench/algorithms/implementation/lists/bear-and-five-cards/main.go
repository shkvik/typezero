package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	cards := shared.ReadInts()
	counts := map[int]int{}

	for _, card := range cards {
		counts[card]++
	}

	total := shared.Sum(cards)
	best := total

	for card, count := range counts {
		if count >= 2 {
			best = min(best, total-min(3, count)*card)
		}
	}

	fmt.Println(best)
}
