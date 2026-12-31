package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

const far = 1000

func main() {
	_, jump := shared.ReadPair()
	lilies := shared.ReadText()
	steps := []int{0}

	for place := 1; place < len(lilies); place++ {
		best := far

		if lilies[place] == '1' {
			best = slices.Min(steps[max(0, place-jump):]) + 1
		}

		steps = append(steps, best)
	}

	last := steps[len(steps)-1]

	if last >= far {
		fmt.Println(-1)
	} else {
		fmt.Println(last)
	}
}
