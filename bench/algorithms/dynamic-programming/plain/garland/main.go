package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

const never = 1_000_000

func main() {
	size := shared.ReadInt()
	evens := size / 2
	// The least complexity by the parity of the last bulb and the number of even ones.
	newBest := func() [2][]int {
		return [2][]int{slices.Repeat([]int{never}, evens+1), slices.Repeat([]int{never}, evens+1)}
	}

	best := newBest()
	best[0][0], best[1][0] = 0, 0

	for _, bulb := range shared.ReadInts() {
		next := newBest()

		for parity := range 2 {
			if bulb != 0 && bulb%2 != parity {
				continue
			}

			for used := 1 - parity; used <= evens; used++ {
				before := used - 1 + parity
				next[parity][used] = min(best[parity][before], best[1-parity][before]+1)
			}
		}

		best = next
	}

	fmt.Println(min(best[0][evens], best[1][evens]))
}
