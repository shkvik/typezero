package main

import (
	"algorithms/shared"
	"fmt"
)

func place(side, x, y int) int {
	switch {
	case y == 0:
		return x
	case x == side:
		return side + y
	case y == side:
		return 3*side - x
	}

	return 4*side - y
}

func main() {
	numbers := shared.ReadInts()
	side := numbers[0]
	distance := shared.Abs(place(side, numbers[1], numbers[2]) - place(side, numbers[3], numbers[4]))
	fmt.Println(min(distance, 4*side-distance))
}
