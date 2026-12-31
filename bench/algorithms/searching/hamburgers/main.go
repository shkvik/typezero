package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	recipe := shared.ReadText()
	kitchen, prices := shared.ReadInts(), shared.ReadInts()
	rubles := shared.ReadInt()
	low, high := 0, 10_000_000_000_000

	for high-low > 1 {
		middle := (low + high) / 2
		cost := 0

		for index, kind := range []string{"B", "S", "C"} {
			cost += max(0, strings.Count(recipe, kind)*middle-kitchen[index]) * prices[index]
		}
		if cost <= rubles {
			low = middle
		} else {
			high = middle
		}
	}

	fmt.Println(low)
}
