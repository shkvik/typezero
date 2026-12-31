package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	shared.ReadInt()
	coins := shared.ReadInts()
	slices.Sort(coins)
	slices.Reverse(coins)
	all, own, taken := shared.Sum(coins), 0, 0

	for 2*own <= all {
		own += coins[taken]
		taken++
	}

	fmt.Println(taken)
}
