package main

import (
	"algorithms/shared"
	"fmt"
	"sort"
)

func ways(most int) int {
	count := 0

	for factor := 2; factor*factor*factor <= most; factor++ {
		count += most / (factor * factor * factor)
	}

	return count
}

func main() {
	wanted := shared.ReadInt()
	least := sort.Search(10_000_000_000_000_000, func(most int) bool { return ways(most) >= wanted })

	if ways(least) != wanted {
		least = -1
	}

	fmt.Println(least)
}
