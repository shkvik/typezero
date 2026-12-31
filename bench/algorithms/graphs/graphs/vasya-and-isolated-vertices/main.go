package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	vertices, edges := shared.ReadPair()
	busy := 0

	for busy*(busy-1)/2 < edges {
		busy++
	}

	fmt.Println(max(0, vertices-2*edges), vertices-busy)
}
