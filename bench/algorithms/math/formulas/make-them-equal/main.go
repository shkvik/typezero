package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func smallestStep(values []int) int {
	switch len(values) {
	case 1:
		return 0
	case 2:
		gap := values[1] - values[0]

		if gap%2 == 0 {
			return gap / 2
		}

		return gap
	case 3:
		if values[2]-values[1] == values[1]-values[0] {
			return values[1] - values[0]
		}
	}

	return -1
}

func main() {
	shared.ReadInt()
	values := shared.ReadInts()
	slices.Sort(values)
	fmt.Println(smallestStep(slices.Compact(values)))
}
