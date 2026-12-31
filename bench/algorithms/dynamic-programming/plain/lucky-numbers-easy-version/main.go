package main

import (
	"algorithms/shared"
	"fmt"
	"math"
	"slices"
)

// fortune gives the fortune of the last number, which gets all the rest.
func fortune(value int, prices []int) int {
	total := 0

	for _, price := range prices {
		if value%10%3 == 0 {
			total += value % 10 / 3 * price
		}

		value /= 10
	}

	return total
}

func main() {
	count := shared.ReadInt()
	prices := shared.ReadInts()
	shared.ReadInt()
	sum := shared.ReadInt()
	best := slices.Repeat([]int{math.MinInt / 4}, sum+1)
	best[0] = 0
	weight := 3

	for _, price := range prices {
		left := min(3*(count-1), sum/weight)

		for taken := 1; left > 0; taken *= 2 {
			items := min(taken, left)

			for place := sum; place >= items*weight; place-- {
				best[place] = max(best[place], best[place-items*weight]+items*price)
			}

			left -= items
		}

		weight *= 10
	}

	most := 0

	for place, value := range best {
		most = max(most, value+fortune(sum-place, prices))
	}

	fmt.Println(most)
}
