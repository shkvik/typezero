package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	candies, people, most, limit := numbers[0], numbers[1], numbers[2], numbers[3]
	best := 0

	for times := 1; times <= limit && times-1 <= (candies-1)/people; times++ {
		parts := people*(times-1) + 1
		size := min(most, candies/parts)

		if size > 0 && (candies/size+people-1)/people == times {
			best = max(best, size*times)
		}
	}

	fmt.Println(best)
}
