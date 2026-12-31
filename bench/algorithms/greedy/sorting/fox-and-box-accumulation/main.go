package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	shared.ReadInt()
	strengths := shared.ReadInts()
	slices.Sort(strengths)
	piles := 1

	for index, strength := range strengths {
		height := strength + 1
		piles = max(piles, (index+height)/height)
	}

	fmt.Println(piles)
}
