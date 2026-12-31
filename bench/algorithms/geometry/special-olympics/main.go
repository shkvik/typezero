package main

import (
	"algorithms/shared"
	"fmt"
)

// isClean says if a circle does not meet the ring whose center is so far away.
func isClean(squared, radius int, ring []int) bool {
	around, inside := radius-ring[3], ring[2]-radius

	return squared >= (radius+ring[3])*(radius+ring[3]) || around >= 0 && around*around >= squared ||
		inside >= 0 && inside*inside >= squared
}

func main() {
	one, other := shared.ReadInts(), shared.ReadInts()
	x, y := one[0]-other[0], one[1]-other[1]
	contours := 0

	for _, radius := range one[2:] {
		if isClean(x*x+y*y, radius, other) {
			contours++
		}
	}

	for _, radius := range other[2:] {
		if isClean(x*x+y*y, radius, one) {
			contours++
		}
	}

	fmt.Println(contours)
}
