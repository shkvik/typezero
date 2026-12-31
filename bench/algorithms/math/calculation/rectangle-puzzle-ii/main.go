package main

import (
	"algorithms/shared"
	"fmt"
)

func common(one, other int) int {
	if other == 0 {
		return one
	}

	return common(other, one%other)
}

func main() {
	numbers := shared.ReadInts()
	n, m, x, y, a, b := numbers[0], numbers[1], numbers[2], numbers[3], numbers[4], numbers[5]
	divisor := common(a, b)
	wide, high := a/divisor, b/divisor
	times := min(n/wide, m/high)
	width, height := times*wide, times*high
	left := min(max(0, x-(width+1)/2), n-width)
	low := min(max(0, y-(height+1)/2), m-height)
	fmt.Println(left, low, left+width, low+height)
}
