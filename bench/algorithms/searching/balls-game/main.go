package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func destroyed(balls []int, place, color int) int {
	row := slices.Insert(slices.Clone(balls), place, color)

	for from := 0; from < len(row); {
		to := from

		for to < len(row) && row[to] == row[from] {
			to++
		}
		if to-from >= 3 {
			row = slices.Delete(row, from, to)
			from = 0
		} else {
			from = to
		}
	}

	return max(0, len(balls)-len(row))
}

func main() {
	_, _, color := shared.ReadTriple()
	balls := shared.ReadInts()
	most := 0

	for place := range len(balls) + 1 {
		most = max(most, destroyed(balls, place, color))
	}

	fmt.Println(most)
}
