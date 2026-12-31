package main

import (
	"algorithms/shared"
	"fmt"
	"math/bits"
	"slices"
)

const far = 100

func main() {
	size := shared.ReadInt()
	numbers := shared.ReadInts()
	// The fewest variables by the set of numbers that are kept.
	costs := slices.Repeat([]int{far}, 1<<size)
	costs[1] = 1

	for step := 1; step < size; step++ {
		// The pairs of the earlier numbers that give this one.
		pairs := []int{}

		for one := range step {
			for other := one; other < step; other++ {
				if numbers[one]+numbers[other] == numbers[step] {
					pairs = append(pairs, 1<<one|1<<other)
				}
			}
		}

		bit := 1 << (step - 1)

		for mask := bit; mask < 2*bit; mask++ {
			cost := costs[mask]

			if cost == far || !slices.ContainsFunc(pairs, func(pair int) bool { return mask&pair == pair }) {
				continue
			}

			whole := mask | 2*bit
			costs[whole] = min(costs[whole], max(cost, bits.OnesCount(uint(mask))+1))

			for rest := mask; rest > 0; rest &= rest - 1 {
				less := whole ^ rest&-rest
				costs[less] = min(costs[less], cost)
			}
		}
	}

	best := slices.Min(costs[1<<(size-1):])

	if best == far {
		best = -1
	}

	fmt.Println(best)
}
