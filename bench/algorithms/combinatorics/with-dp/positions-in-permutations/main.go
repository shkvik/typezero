package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	size, wanted := shared.ReadPair()
	factorials := shared.NewFactorials(size, modulo)
	// The ways to fill some good places; bit 1 of a state is the value of the place, bit 0 is the next one.
	ways := make([][4]int, size+2)
	ways[0][0] = 1

	for place := 1; place <= size; place++ {
		next := make([][4]int, size+2)

		for good := range place {
			for state, count := range ways[good] {
				shifted := state & 1 * 2
				next[good][shifted] = (next[good][shifted] + count) % modulo

				if place > 1 && state&2 == 0 {
					next[good+1][shifted] = (next[good+1][shifted] + count) % modulo
				}
				if place < size {
					next[good+1][shifted+1] = (next[good+1][shifted+1] + count) % modulo
				}
			}
		}

		ways = next
	}

	result := 0

	for good := wanted; good <= size; good++ {
		part := shared.Sum(ways[good][:]) % modulo * factorials.Of(size-good) % modulo
		part = part * factorials.Choose(good, wanted) % modulo

		if (good-wanted)%2 == 1 {
			part = modulo - part
		}

		result += part
	}

	fmt.Println(result % modulo)
}
