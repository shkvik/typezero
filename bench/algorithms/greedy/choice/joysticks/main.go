package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	low, high := shared.ReadPair()
	minutes := 0

	for low > 0 && high > 0 && (low > 1 || high > 1) {
		if low > high {
			low, high = high, low
		}

		low++
		high -= 2
		minutes++
	}

	fmt.Println(minutes)
}
