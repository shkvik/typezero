package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	red, blue := shared.ReadPair()
	all := red + blue
	redSide, blueSide, least := 1, 1, 0

	for side := 1; side*side <= all; side++ {
		if red%side == 0 {
			redSide = side
		}
		if blue%side == 0 {
			blueSide = side
		}

		other := all / side

		if all%side == 0 && (red <= other*redSide || blue <= other*blueSide) {
			least = 2 * (side + other)
		}
	}

	fmt.Println(least)
}
