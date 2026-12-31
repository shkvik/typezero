package main

import (
	"algorithms/shared"
	"fmt"
)

func weight(number int) int {
	unit := 1

	for unit <= number {
		unit *= 10
	}

	return number * (unit - 1 - number)
}

func main() {
	low, high := shared.ReadPair()
	best := max(weight(low), weight(high))

	for unit := 10; unit <= 10_000_000_000; unit *= 10 {
		middle := unit / 2

		if middle >= low && middle <= high {
			best = max(best, weight(middle))
		}
	}

	fmt.Println(best)
}
