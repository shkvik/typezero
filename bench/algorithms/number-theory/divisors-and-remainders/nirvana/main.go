package main

import (
	"algorithms/shared"
	"fmt"
)

func product(value int) int {
	if value == 0 {
		return 1
	}

	return product(value/10) * (value % 10)
}

func main() {
	most := shared.ReadInt()
	best := product(most)

	for unit := 10; unit <= most; unit *= 10 {
		best = max(best, product(most/unit*unit-1))
	}

	fmt.Println(best)
}
