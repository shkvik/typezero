package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	wanted := shared.ReadInt()
	growth := shared.ReadInts()
	slices.Sort(growth)
	slices.Reverse(growth)
	height, months := 0, 0

	for height < wanted && months < len(growth) {
		height += growth[months]
		months++
	}
	if height < wanted {
		months = -1
	}

	fmt.Println(months)
}
