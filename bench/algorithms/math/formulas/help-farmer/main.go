package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	left := shared.ReadInt()
	stolen := []int{}

	for first := 1; first*first*first <= left; first++ {
		if left%first != 0 {
			continue
		}

		rest := left / first

		for second := first; second*second <= rest; second++ {
			if rest%second != 0 {
				continue
			}

			sides := []int{first, second, rest / second}

			for _, high := range sides {
				others := sides[0] + sides[1] + sides[2] - high
				stolen = append(stolen, (high+1)*(left/high+2*others+4)-left)
			}
		}
	}

	slices.Sort(stolen)
	fmt.Println(stolen[0], stolen[len(stolen)-1])
}
