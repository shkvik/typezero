package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	number := shared.ReadInt()
	lucky := []int{4, 7, 44, 47, 74, 77, 444, 447, 474, 477, 744, 747, 774, 777}

	if slices.ContainsFunc(lucky, func(own int) bool { return number%own == 0 }) {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
