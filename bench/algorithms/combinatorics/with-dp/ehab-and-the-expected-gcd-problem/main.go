package main

import (
	"algorithms/shared"
	"fmt"
	"math/bits"
)

const modulo = 1_000_000_007

func main() {
	size := shared.ReadInt()
	twos := bits.Len(uint(size)) - 1
	multiples := func(two, three int) int { return size / (1 << two * (1 + 2*three)) }
	// The ways to have the divisor 2^two * 3^three after some places.
	ways := make([][2]int, twos+2)
	ways[twos][0] = 1

	if twos > 0 && 3<<(twos-1) <= size {
		ways[twos-1][1] = 1
	}

	for place := 1; place < size; place++ {
		for two := range twos + 1 {
			for three := range 2 {
				own := multiples(two, three)
				sum := ways[two][three]*max(0, own-place) + ways[two+1][three]*(own-multiples(two+1, three))

				if three == 0 {
					sum += ways[two][1] * (own - multiples(two, 1))
				}

				ways[two][three] = sum % modulo
			}
		}
	}

	fmt.Println(ways[0][0])
}
