package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	a, b, w, x, c := numbers[0], numbers[1], numbers[2], numbers[3], numbers[4]
	low, high := -1, 10_000_000_000_000

	for high-low > 1 {
		middle := (low + high) / 2
		taken, steps := middle*x-b, 0

		if taken > 0 {
			steps = (taken-1)/w + 1
		}
		if c-middle <= a-steps {
			high = middle
		} else {
			low = middle
		}
	}

	fmt.Println(high)
}
