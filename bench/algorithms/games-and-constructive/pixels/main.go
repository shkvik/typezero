package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	a, b, c := shared.ReadTriple()
	best := a + b + c

	for _, fight := range [][2]int{{a, b}, {b, c}, {a, c}} {
		if fight[0]%2 == fight[1]%2 {
			best = min(best, max(fight[0], fight[1]))
		}
	}

	fmt.Println(best)
}
