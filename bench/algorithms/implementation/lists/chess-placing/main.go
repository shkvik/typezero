package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	shared.ReadInt()
	pieces := shared.ReadInts()
	slices.Sort(pieces)
	black, white := 0, 0

	for index, place := range pieces {
		black += shared.Abs(place - 1 - 2*index)
		white += shared.Abs(place - 2 - 2*index)
	}

	fmt.Println(min(black, white))
}
