package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	plates, first, second := shared.ReadTriple()
	best := 0

	for pieces := 1; pieces <= min(first, second); pieces++ {
		if first/pieces+second/pieces >= plates {
			best = pieces
		}
	}

	fmt.Println(best)
}
