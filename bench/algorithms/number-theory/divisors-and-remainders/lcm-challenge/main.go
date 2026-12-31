package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	most := shared.ReadInt()

	switch {
	case most <= 2:
		fmt.Println(most)
	case most%2 == 1:
		fmt.Println(most * (most - 1) * (most - 2))
	case most%3 != 0:
		fmt.Println(most * (most - 1) * (most - 3))
	default:
		fmt.Println((most - 1) * (most - 2) * (most - 3))
	}
}
