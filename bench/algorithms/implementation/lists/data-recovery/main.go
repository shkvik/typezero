package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	numbers := shared.ReadInts()
	steps, known, least, most := numbers[0], numbers[1], numbers[2], numbers[3]
	temperatures := shared.ReadInts()
	missing := 0

	for _, own := range []int{least, most} {
		if !slices.Contains(temperatures, own) {
			missing++
		}
	}

	isInside := slices.Min(temperatures) >= least && slices.Max(temperatures) <= most

	if isInside && steps-known >= missing {
		fmt.Println("Correct")
	} else {
		fmt.Println("Incorrect")
	}
}
