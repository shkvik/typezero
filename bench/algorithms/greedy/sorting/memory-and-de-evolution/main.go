package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	large, small := shared.ReadPair()
	low, middle, high := small, small, small
	seconds := 0

	for low < large {
		low, middle, high = middle, high, min(large, middle+high-1)
		seconds++
	}

	fmt.Println(seconds)
}
