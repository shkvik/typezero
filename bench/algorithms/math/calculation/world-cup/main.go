package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	left, first, second := shared.ReadTriple()
	one, other := first-1, second-1
	round := 0

	for one != other {
		one /= 2
		other /= 2
		left /= 2
		round++
	}
	if left == 1 {
		fmt.Println("Final!")
	} else {
		fmt.Println(round)
	}
}
