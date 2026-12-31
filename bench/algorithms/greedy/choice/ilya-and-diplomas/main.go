package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	left := shared.ReadInt()
	var least, most [3]int

	for degree := range 3 {
		least[degree], most[degree] = shared.ReadPair()
		left -= least[degree]
	}

	for degree := range 3 {
		more := min(left, most[degree]-least[degree])
		left -= more
		fmt.Print(least[degree]+more, " ")
	}
}
