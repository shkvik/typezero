package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	squares := shared.ReadInt()
	side := 0

	for (side+1)*(side+1) <= squares {
		side++
	}

	rest := squares - side*side

	switch {
	case rest == 0:
		fmt.Println(2 * side)
	case rest <= side:
		fmt.Println(2*side + 1)
	default:
		fmt.Println(2*side + 2)
	}
}
