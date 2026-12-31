package main

import (
	"algorithms/shared"
	"fmt"
	"math"
	"slices"
)

func main() {
	_, needed := shared.ReadPair()
	steps := map[int][]int{}

	for _, number := range shared.ReadInts() {
		value, count := number, 0

		for ; value > 0; value /= 2 {
			steps[value] = append(steps[value], count)
			count++
		}

		steps[0] = append(steps[0], count)
	}

	best := math.MaxInt

	for _, counts := range steps {
		if len(counts) < needed {
			continue
		}

		slices.Sort(counts)
		sum := 0

		for _, count := range counts[:needed] {
			sum += count
		}

		best = min(best, sum)
	}

	fmt.Println(best)
}
