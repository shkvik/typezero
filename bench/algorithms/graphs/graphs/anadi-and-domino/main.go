package main

import (
	"algorithms/shared"
	"fmt"
	"math/bits"
)

func main() {
	vertices, edges := shared.ReadPair()
	near := make([]uint, vertices)

	for range edges {
		first, second := shared.ReadPair()
		near[first-1] |= 1 << second
		near[second-1] |= 1 << first
	}

	// Two of seven vertices get the same number, and their common neighbours lose an edge.
	lost := edges

	if vertices < 7 {
		lost = 0
	}

	for index, first := range near {
		for _, second := range near[index+1:] {
			lost = min(lost, bits.OnesCount(first&second))
		}
	}

	fmt.Println(edges - lost)
}
