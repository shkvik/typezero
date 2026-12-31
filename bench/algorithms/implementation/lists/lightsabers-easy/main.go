package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	_, colors := shared.ReadPair()
	knights, wanted := shared.ReadInts(), shared.ReadInts()
	size := shared.Sum(wanted)
	isPossible := false

	for start := 0; start+size <= len(knights); start++ {
		counts := make([]int, colors)

		for _, color := range knights[start : start+size] {
			counts[color-1]++
		}

		isPossible = isPossible || slices.Equal(counts, wanted)
	}
	if isPossible {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
