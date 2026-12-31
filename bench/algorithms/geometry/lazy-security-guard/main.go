package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	blocks, side := shared.ReadInt(), 1

	for side*side < blocks {
		side++
	}
	if side*(side-1) >= blocks {
		fmt.Println(4*side - 2)
	} else {
		fmt.Println(4 * side)
	}
}
