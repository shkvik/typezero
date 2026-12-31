package main

import (
	"algorithms/shared"
	"fmt"
	"math"
	"slices"
)

// smallest gives the least difference over all the orders of the digits that begin with the given one.
func smallest(numbers []string, order []int, size int) int {
	best := math.MaxInt

	if len(order) < size {
		for place := range size {
			if !slices.Contains(order, place) {
				best = min(best, smallest(numbers, append(order, place), size))
			}
		}

		return best
	}

	least, most := math.MaxInt, 0

	for _, number := range numbers {
		value := 0

		for _, place := range order {
			value = value*10 + int(number[place]-'0')
		}

		least, most = min(least, value), max(most, value)
	}

	return most - least
}

func main() {
	count, size := shared.ReadPair()
	numbers := []string{}

	for range count {
		numbers = append(numbers, shared.ReadText())
	}

	fmt.Println(smallest(numbers, []int{}, size))
}
