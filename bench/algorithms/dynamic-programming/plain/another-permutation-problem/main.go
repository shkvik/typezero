package main

import (
	"algorithms/shared"
	"fmt"
)

// costOf gives the cost of the numbers in order, the last of them turned around.
func costOf(size, start int) int {
	sum, most := 0, 0

	for place := 1; place <= size; place++ {
		value := place

		if place >= start {
			value = size + start - place
		}

		sum += value * place
		most = max(most, value*place)
	}

	return sum - most
}

func main() {
	for range shared.ReadInt() {
		size := shared.ReadInt()
		best := 0

		for start := 1; start <= size; start++ {
			best = max(best, costOf(size, start))
		}

		fmt.Println(best)
	}
}
