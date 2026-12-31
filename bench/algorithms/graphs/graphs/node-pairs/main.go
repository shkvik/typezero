package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	pairs := shared.ReadInt()
	nodes := []int{0}

	for count := 1; count <= pairs; count++ {
		best := 2 * count

		for size := 2; size*(size-1)/2 <= count; size++ {
			best = min(best, nodes[count-size*(size-1)/2]+size)
		}

		nodes = append(nodes, best)
	}

	least := nodes[pairs]
	fmt.Println(least, least*(least-1)/2-pairs)
}
