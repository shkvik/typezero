package main

import (
	"algorithms/shared"
	"fmt"
	"math/bits"
	"slices"
)

func main() {
	first, second := shared.ReadPair()
	width, height := min(first, second), max(first, second)
	masks := 1 << width
	newCosts := func() [][]int {
		costs := make([][]int, masks)

		for mask := range costs {
			costs[mask] = slices.Repeat([]int{1000}, masks)
		}

		return costs
	}

	// The fewest cells with spiders by the cells of the last two rows.
	costs := newCosts()

	for mask := range masks {
		costs[0][mask] = bits.OnesCount(uint(mask))
	}

	for range height {
		next := newCosts()

		for above, row := range costs {
			for own, cost := range row {
				near := above | own | own<<1 | own>>1

				for below := range masks {
					if (near|below)&(masks-1) == masks-1 {
						next[own][below] = min(next[own][below], cost+bits.OnesCount(uint(below)))
					}
				}
			}
		}

		costs = next
	}

	best := 1000

	for _, row := range costs {
		best = min(best, row[0])
	}

	fmt.Println(width*height - best)
}
