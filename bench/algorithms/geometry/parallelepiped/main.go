package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	first, second, third := shared.ReadTriple()
	a := 1

	for first%a != 0 || second%a != 0 || first/a*(second/a) != third {
		a++
	}

	fmt.Println(4 * (a + first/a + second/a))
}
