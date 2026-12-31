package main

import (
	"algorithms/shared"
	"fmt"
	"math"
	"slices"
)

func main() {
	shared.ReadInt()
	weights := shared.ReadInts()
	slices.Sort(weights)
	best := math.MaxInt

	for first := range weights {
		for second := first + 1; second < len(weights); second++ {
			paired := slices.Concat(weights[:first], weights[first+1:second], weights[second+1:])
			sum := 0

			for index := 0; index < len(paired); index += 2 {
				sum += paired[index+1] - paired[index]
			}

			best = min(best, sum)
		}
	}

	fmt.Println(best)
}
