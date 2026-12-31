package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	last := shared.ReadInt()
	largest := make([]int, last+1)

	for factor := 2; factor <= last; factor++ {
		if largest[factor] == 0 {
			for multiple := 2 * factor; multiple <= last; multiple += factor {
				largest[multiple] = factor
			}
		}
	}

	best := last

	for middle := last - largest[last] + 1; middle <= last; middle++ {
		if largest[middle] > 0 {
			best = min(best, middle-largest[middle]+1)
		}
	}

	fmt.Println(best)
}
