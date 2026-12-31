package main

import (
	"algorithms/shared"
	"fmt"
)

func written(start, factor int) int {
	sum := 0

	for own := start; own > 0; own /= factor {
		sum += own
	}

	return sum
}

func main() {
	lines, factor := shared.ReadPair()
	low, high := 0, lines

	for high-low > 1 {
		middle := (low + high) / 2

		if written(middle, factor) >= lines {
			high = middle
		} else {
			low = middle
		}
	}

	fmt.Println(high)
}
