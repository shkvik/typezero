package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	side, x, y := shared.ReadTriple()
	low, high := min(x, y), max(x, y)

	switch {
	case low > 0 && high < side:
		fmt.Println(0)
	case low < 0 || high > side:
		fmt.Println(2)
	default:
		fmt.Println(1)
	}
}
