package main

import (
	"algorithms/shared"
	"cmp"
	"fmt"
)

func main() {
	first, second := shared.ReadPair()
	counts := [3]int{}

	for dice := 1; dice <= 6; dice++ {
		counts[cmp.Compare(shared.Abs(dice-first), shared.Abs(dice-second))+1]++
	}

	fmt.Println(counts[0], counts[1], counts[2])
}
