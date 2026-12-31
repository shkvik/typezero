package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	_, volume := shared.ReadPair()
	mugs := shared.ReadInts()

	if shared.Sum(mugs)-slices.Max(mugs) <= volume {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
