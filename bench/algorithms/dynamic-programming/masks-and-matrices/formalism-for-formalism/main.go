package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	length := shared.ReadInt()
	var near [10]int

	for range shared.ReadInt() {
		first, second := shared.ReadPair()
		near[first] |= 1 << second
		near[second] |= 1 << first
	}

	// The digits that can not be put next: a smaller one could have been moved before.
	ways := make([]int, 1024)
	ways[0] = 1

	for range length {
		next := make([]int, 1024)

		for mask, count := range ways {
			for digit, own := range near {
				if mask>>digit&1 == 0 {
					goal := own & (1<<digit - 1 | mask)
					next[goal] = (next[goal] + count) % modulo
				}
			}
		}

		ways = next
	}

	fmt.Println(shared.Sum(ways) % modulo)
}
