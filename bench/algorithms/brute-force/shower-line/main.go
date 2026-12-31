package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func happiest(rows [][]int, order []int) int {
	if len(order) == 5 {
		both := func(one, other int) int { return rows[order[one]][order[other]] + rows[order[other]][order[one]] }

		return both(0, 1) + both(1, 2) + 2*both(2, 3) + 2*both(3, 4)
	}

	best := 0

	for person := range 5 {
		if !slices.Contains(order, person) {
			best = max(best, happiest(rows, append(order, person)))
		}
	}

	return best
}

func main() {
	rows := [][]int{shared.ReadInts(), shared.ReadInts(), shared.ReadInts(), shared.ReadInts(), shared.ReadInts()}
	fmt.Println(happiest(rows, []int{}))
}
