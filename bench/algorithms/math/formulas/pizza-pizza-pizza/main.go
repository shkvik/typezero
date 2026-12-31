package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	slices := shared.ReadInt() + 1

	switch {
	case slices == 1:
		fmt.Println(0)
	case slices%2 == 0:
		fmt.Println(slices / 2)
	default:
		fmt.Println(slices)
	}
}
