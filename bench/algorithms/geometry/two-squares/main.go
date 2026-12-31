package main

import (
	"algorithms/shared"
	"fmt"
)

// bounds gives the least and the largest coordinate along each axis.
func bounds(points []int) (int, int, int, int) {
	return min(points[0], points[2], points[4], points[6]), max(points[0], points[2], points[4], points[6]),
		min(points[1], points[3], points[5], points[7]), max(points[1], points[3], points[5], points[7])
}

func main() {
	left, right, low, high := bounds(shared.ReadInts())
	fromX, toX, fromY, toY := bounds(shared.ReadInts())
	middle, height := (fromX+toX)/2, (fromY+toY)/2
	isCommon := false

	for x := left; x <= right; x++ {
		for y := low; y <= high; y++ {
			isCommon = isCommon || shared.Abs(x-middle)+shared.Abs(y-height) <= toX-middle
		}
	}
	if isCommon {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
