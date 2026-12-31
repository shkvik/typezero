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
	a, b, left := shared.ReadTriple()
	turn := 0

	for {
		taken := common([]int{a, b}[turn], left)

		if taken > left {
			break
		}

		left -= taken
		turn = 1 - turn
	}

	fmt.Println(1 - turn)
}
