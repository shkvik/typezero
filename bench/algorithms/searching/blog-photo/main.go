package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	height, width := shared.ReadPair()
	bestHeight, bestWidth := 0, 0
	check := func(own, other int) {
		area, best := own*other, bestHeight*bestWidth

		if area > best || area == best && own > bestHeight {
			bestHeight, bestWidth = own, other
		}
	}

	for side := 1; side <= max(height, width); side *= 2 {
		across, down := min(width, side*5/4), min(height, side*5/4)

		if side <= height && across*5 >= side*4 {
			check(side, across)
		}
		if side <= width && down*5 >= side*4 {
			check(down, side)
		}
	}

	fmt.Println(bestHeight, bestWidth)
}
