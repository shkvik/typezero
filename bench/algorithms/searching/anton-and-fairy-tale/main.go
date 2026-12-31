package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	size, grains := shared.ReadPair()

	if size <= grains {
		fmt.Println(size)

		return
	}

	low, high := 0, 2_000_000_000

	for high-low > 1 {
		middle := (low + high) / 2

		if middle*(middle+1)/2 >= size-grains {
			high = middle
		} else {
			low = middle
		}
	}

	fmt.Println(grains + high)
}
