package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	spots, height, limits := shared.ReadTriple()
	heights := slices.Repeat([]int{height}, spots)

	for range limits {
		from, to, most := shared.ReadTriple()

		for spot := from - 1; spot < to; spot++ {
			heights[spot] = min(heights[spot], most)
		}
	}

	sum := 0

	for _, own := range heights {
		sum += own * own
	}

	fmt.Println(sum)
}
