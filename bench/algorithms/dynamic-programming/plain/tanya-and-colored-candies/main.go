package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

const far = 1_000_000

func main() {
	count, start, wanted := shared.ReadTriple()
	candies := shared.ReadInts()
	colors := shared.ReadText()
	order := make([]int, count)

	for index := range order {
		order[index] = index
	}

	slices.SortFunc(order, func(a, b int) int { return candies[a] - candies[b] })
	// The least time to come to a box and to have so many candies.
	times := make([][]int, count)
	best := far

	for _, box := range order {
		own := candies[box]
		times[box] = slices.Repeat([]int{far}, wanted+1)
		times[box][min(wanted, own)] = shared.Abs(box + 1 - start)

		for _, before := range order {
			if candies[before] >= own {
				break
			}
			if colors[before] == colors[box] {
				continue
			}

			for sum, time := range times[before] {
				goal := min(wanted, sum+own)
				times[box][goal] = min(times[box][goal], time+shared.Abs(box-before))
			}
		}

		best = min(best, times[box][wanted])
	}
	if best >= far {
		best = -1
	}

	fmt.Println(best)
}
