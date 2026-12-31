package main

import (
	"algorithms/shared"
	"fmt"
)

func smallestFactor(value int) int {
	for factor := 2; factor*factor <= value; factor++ {
		if value%factor == 0 {
			return factor
		}
	}

	return value
}

func highest(floors, reach int) int {
	if floors == 1 || reach == 0 {
		return 1
	}

	top := min(floors, 2*reach)

	if top%2 == 0 || top-top/smallestFactor(top) <= reach {
		return top
	}

	return top - 1
}

func main() {
	floors, reach, start := shared.ReadTriple()
	fmt.Println(start * highest(floors/start, reach/start))
}
