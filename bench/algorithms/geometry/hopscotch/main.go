package main

import (
	"algorithms/shared"
	"fmt"
)

func square(side, x, y int) int {
	row := y / side

	switch {
	case y%side == 0:
		return -1
	case row < 2 && 2*shared.Abs(x) < side:
		return row + 1
	case row > 2 && row%2 == 1 && 2*shared.Abs(x) < side:
		return 5 + (row-3)/2*3
	case row < 2 || row%2 == 1 || x == 0 || shared.Abs(x) >= side:
		return -1
	case x < 0:
		return 3 + (row-2)/2*3
	}

	return 4 + (row-2)/2*3
}

func main() {
	fmt.Println(square(shared.ReadTriple()))
}
