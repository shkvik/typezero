package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	last := shared.ReadInt() - 1
	weight := 0
	// Each vertex is linked by an edge as heavy as its lowest bit.
	for bit := 1; bit <= last; bit *= 2 {
		weight += (last/bit - last/(2*bit)) * bit
	}

	fmt.Println(weight)
}
