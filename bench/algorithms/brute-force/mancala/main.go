package main

import (
	"algorithms/shared"
	"fmt"
)

func scoreFrom(holes []int, start int) int {
	stones := holes[start]

	if stones == 0 {
		return 0
	}

	score := 0

	for hole, count := range holes {
		if hole == start {
			count = 0
		}

		count += stones / 14

		if (hole-start+13)%14 < stones%14 {
			count++
		}
		if count%2 == 0 {
			score += count
		}
	}

	return score
}

func main() {
	holes := shared.ReadInts()
	best := 0

	for start := range holes {
		best = max(best, scoreFrom(holes, start))
	}

	fmt.Println(best)
}
