package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func powersOf(base, size int) []int {
	powers := []int{1}

	for index := range size {
		powers = append(powers, powers[index]*base%modulo)
	}

	return powers
}

func main() {
	vertices, distance := shared.ReadPair()
	factorials := shared.NewFactorials(1_000_000, modulo)
	weights := powersOf(distance, vertices)
	forests := powersOf(vertices, vertices)
	total := 0
	// The path between the two vertices has so many edges, and the others are a forest on its vertices.
	for edges := 1; edges < vertices && edges <= distance; edges++ {
		rest := vertices - edges - 1
		path := factorials.Arrange(vertices-2, edges-1) * factorials.Choose(distance-1, edges-1) % modulo
		trees := 1

		if rest > 0 {
			trees = (edges + 1) * forests[rest-1] % modulo
		}

		total = (total + path*weights[rest]%modulo*trees) % modulo
	}

	fmt.Println(total)
}
