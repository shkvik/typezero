package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	size := shared.ReadInt()
	lengths := make([][]int, size)

	for row := range lengths {
		lengths[row] = shared.ReadInts()
	}

	for middle := range size {
		for from := range size {
			for to := range size {
				lengths[from][to] = min(lengths[from][to], lengths[from][middle]+lengths[middle][to])
			}
		}
	}

	longest := 0

	for _, line := range lengths {
		longest = max(longest, slices.Max(line))
	}

	fmt.Println(longest)
}
