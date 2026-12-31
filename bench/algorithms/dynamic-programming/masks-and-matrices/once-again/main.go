package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	size, times := shared.ReadPair()
	numbers := shared.ReadInts()
	rounds := min(size, times)
	var lengths, counts [301]int

	for range rounds {
		for _, number := range numbers {
			lengths[number] = slices.Max(lengths[:number+1]) + 1
		}
	}

	for _, number := range numbers {
		counts[number]++
	}

	fmt.Println(slices.Max(lengths[:]) + (times-rounds)*slices.Max(counts[:]))
}
