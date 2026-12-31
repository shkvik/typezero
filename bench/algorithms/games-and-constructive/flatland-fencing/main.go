package main

import (
	"fmt"
)

func main() {
	var x1, x2, low, high int
	fmt.Scan(&x1, &x2, &low, &high)
	turn := 1
	// The moves are turned so that the longer ones go forward.
	if high < 0 {
		turn, low, high = -1, -high, -low
	}

	gap := (x2 - x1) * turn

	if gap >= low && gap <= high {
		fmt.Println("FIRST")
		fmt.Println(x2)

		return
	}
	if low <= 0 || gap < 0 {
		fmt.Println("DRAW")

		return
	}

	switch rest := gap % (low + high); {
	case rest == 0:
		fmt.Println("SECOND")
	case rest >= low && rest <= high:
		fmt.Println("FIRST")
		fmt.Println(x1 + rest*turn)
	default:
		fmt.Println("DRAW")
	}
}
