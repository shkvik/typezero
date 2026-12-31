package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	rank := shared.ReadInt()
	low, high := 2, 2_000_000_000

	for high-low > 1 {
		middle := (low + high) / 2

		if (middle+1)/2-1+max(0, middle/4-1) >= rank {
			high = middle
		} else {
			low = middle
		}
	}

	fmt.Println(high)
}
