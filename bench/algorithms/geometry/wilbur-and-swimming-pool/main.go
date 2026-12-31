package main

import (
	"algorithms/shared"
	"fmt"
	"math"
)

func main() {
	left, right, low, high := math.MaxInt, math.MinInt, math.MaxInt, math.MinInt

	for range shared.ReadInt() {
		x, y := shared.ReadPair()
		left, right, low, high = min(left, x), max(right, x), min(low, y), max(high, y)
	}
	if left == right || low == high {
		fmt.Println(-1)

		return
	}

	fmt.Println((right - left) * (high - low))
}
