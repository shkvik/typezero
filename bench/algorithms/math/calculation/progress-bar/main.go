package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	squares, most, percent := shared.ReadTriple()
	left := squares * most * percent / 100

	for range squares {
		own := min(most, left)
		fmt.Print(own, " ")
		left -= own
	}
}
