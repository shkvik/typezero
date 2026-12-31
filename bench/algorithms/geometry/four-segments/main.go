package main

import (
	"algorithms/shared"
	"fmt"
	"math"
	"slices"
)

func main() {
	segments := [][4]int{}
	left, low, right, high := math.MaxInt, math.MaxInt, math.MinInt, math.MinInt

	for range 4 {
		ends := shared.ReadInts()
		x1, x2 := min(ends[0], ends[2]), max(ends[0], ends[2])
		y1, y2 := min(ends[1], ends[3]), max(ends[1], ends[3])
		segments = append(segments, [4]int{x1, y1, x2, y2})
		left, low, right, high = min(left, x1), min(low, y1), max(right, x2), max(high, y2)
	}

	isWhole := left < right && low < high
	for _, side := range [][4]int{{left, low, right, low}, {left, high, right, high}, {left, low, left, high},
		{right, low, right, high}} {
		isWhole = isWhole && slices.Contains(segments, side)
	}
	if isWhole {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
