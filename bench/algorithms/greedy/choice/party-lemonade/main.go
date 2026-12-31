package main

import (
	"algorithms/shared"
	"fmt"
	"math"
)

func main() {
	_, left := shared.ReadPair()
	costs := shared.ReadInts()

	for index := 1; index < len(costs); index++ {
		costs[index] = min(costs[index], 2*costs[index-1])
	}

	spent, best := 0, math.MaxInt

	for index := len(costs) - 1; index >= 0; index-- {
		volume := 1 << index
		spent += left / volume * costs[index]
		left %= volume

		if left > 0 {
			best = min(best, spent+costs[index])
		} else {
			best = min(best, spent)
		}
	}

	fmt.Println(best)
}
