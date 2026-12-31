package main

import (
	"algorithms/shared"
	"fmt"
	"math/bits"
)

func main() {
	size, roads, ends := shared.ReadTriple()
	all := 1 << size
	links := make([]int, size)
	// The trees by the set of junctions and the set of the dead ends.
	ways := make([][]int, all)

	for mask := range ways {
		ways[mask] = make([]int, all)
	}

	for range roads {
		first, second := shared.ReadPair()
		pair := 1<<(first-1) | 1<<(second-1)
		links[first-1] |= 1 << (second - 1)
		links[second-1] |= 1 << (first - 1)
		ways[pair][pair] = 1
	}

	for mask := range all - 1 {
		for leaves, count := range ways[mask] {
			if count == 0 {
				continue
			}

			for from := range size {
				for to := range size {
					if mask>>from&1 == 0 || mask>>to&1 == 1 || links[from]>>to&1 == 0 {
						continue
					}

					// The new dead end has to be the last one, so each tree is built only once.
					if next := leaves&^(1<<from) | 1<<to; next>>to == 1 {
						ways[mask|1<<to][next] += count
					}
				}
			}
		}
	}

	total := 0

	for leaves, count := range ways[all-1] {
		if bits.OnesCount(uint(leaves)) == ends {
			total += count
		}
	}

	fmt.Println(total)
}
