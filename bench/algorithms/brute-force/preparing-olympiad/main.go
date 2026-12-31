package main

import (
	"algorithms/shared"
	"fmt"
	"math"
)

func main() {
	numbers := shared.ReadInts()
	count, least, most, gap := numbers[0], numbers[1], numbers[2], numbers[3]
	problems := shared.ReadInts()
	ways := 0

	for mask := 1; mask < 1<<count; mask++ {
		sum, easiest, hardest := 0, math.MaxInt, 0

		for index, own := range problems {
			if mask>>index&1 == 1 {
				sum += own
				easiest = min(easiest, own)
				hardest = max(hardest, own)
			}
		}
		if sum >= least && sum <= most && hardest-easiest >= gap {
			ways++
		}
	}

	fmt.Println(ways)
}
