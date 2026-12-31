package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	x, y := shared.ReadPair()
	side := shared.Abs(x) + shared.Abs(y)
	high := side

	if y < 0 {
		high = -side
	}
	if x > 0 {
		fmt.Println(0, high, side, 0)
	} else {
		fmt.Println(-side, 0, 0, high)
	}
}
