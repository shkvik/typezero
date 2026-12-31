package main

import (
	"algorithms/shared"
	"fmt"
	"math"
	"slices"
)

func main() {
	shared.ReadInt()
	limits := shared.ReadInts()
	slices.Sort(limits)
	slices.Reverse(limits)
	length, last := 0, math.MaxInt

	for _, limit := range limits {
		last = max(0, min(limit, last-1))
		length += last
	}

	fmt.Println(length)
}
