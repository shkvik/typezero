package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

const far = 1_000_000

func pairs(count int) int {
	return count * (count - 1) / 2
}

func main() {
	size := shared.ReadInt()
	shields := []int{}

	for index, own := range shared.ReadInts() {
		if own == 1 {
			shields = append(shields, index)
		}
	}

	most := pairs(size)
	newTable := func() [][]int {
		table := make([][]int, size+1)

		for place := range table {
			table[place] = slices.Repeat([]int{far}, most+1)
		}

		return table
	}

	// The pairs without a shield between them by the first free place and the moves that are used.
	open := newTable()
	open[0][0] = 0

	for index, shield := range shields {
		next := newTable()

		for before := index; before <= size; before++ {
			for place := before; place < size; place++ {
				cost, gap := shared.Abs(place-shield), pairs(place-before)
				goal := next[place+1]

				for spent := cost; spent <= most; spent++ {
					goal[spent] = min(goal[spent], open[before][spent-cost]+gap)
				}
			}
		}

		open = next
	}

	best := far

	for spent := range most + 1 {
		for last := range size + 1 {
			best = min(best, open[last][spent]+pairs(size-last))
		}

		fmt.Print(pairs(size-len(shields))-best, " ")
	}
}
