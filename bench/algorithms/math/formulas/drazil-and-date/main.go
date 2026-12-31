package main

import (
	"algorithms/shared"
	"fmt"
)

func abs(value int) int {
	return max(value, -value)
}

func main() {
	x, y, steps := shared.ReadTriple()
	spare := steps - abs(x) - abs(y)

	if spare >= 0 && spare%2 == 0 {
		fmt.Println("Yes")
	} else {
		fmt.Println("No")
	}
}
