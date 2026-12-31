package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

const far = 1000

func differ(one, other int) int {
	if one == other {
		return 0
	}

	return 1
}

func main() {
	rows, columns := shared.ReadPair()
	shoes := []int{}

	for range rows {
		shoes = append(shoes, shared.ReadInts()...)
	}

	// The least changes by the set of the taken places among the next ones, one for each column.
	costs := slices.Repeat([]int{far}, 1<<columns)
	costs[0] = 0

	for cell, shoe := range shoes {
		column := cell % columns
		bit := 1 << column
		next := slices.Repeat([]int{far}, len(costs))

		for mask, cost := range costs {
			if cost == far {
				continue
			}
			if mask&bit != 0 {
				next[mask^bit] = min(next[mask^bit], cost)
				continue
			}
			if cell+columns < len(shoes) {
				next[mask|bit] = min(next[mask|bit], cost+differ(shoes[cell+columns], shoe))
			}
			if column+1 < columns && mask&(2*bit) == 0 {
				next[mask|2*bit] = min(next[mask|2*bit], cost+differ(shoes[cell+1], shoe))
			}
		}

		costs = next
	}

	fmt.Println(costs[0])
}
