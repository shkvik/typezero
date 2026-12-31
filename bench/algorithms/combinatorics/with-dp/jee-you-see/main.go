package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

// upTo gives the arrays with the given xor and a sum up to the limit, bit after bit from the highest one.
func upTo(factorials *shared.Factorials, count, xor, limit int) int {
	most := 2*count + 2
	ways := make([]int, most+1)
	ways[0] = 1

	for bit := 60; bit >= 0; bit-- {
		next := make([]int, most+1)

		for left, way := range ways {
			if way == 0 {
				continue
			}

			room := min(most, 2*left+limit>>bit&1)

			for ones := xor >> bit & 1; ones <= min(room, count); ones += 2 {
				next[room-ones] = (next[room-ones] + way*factorials.Choose(count, ones)) % modulo
			}
		}

		ways = next
	}

	return shared.Sum(ways) % modulo
}

func main() {
	var count, low, high, xor int
	fmt.Scan(&count, &low, &high, &xor)
	factorials := shared.NewFactorials(count, modulo)
	fmt.Println((upTo(factorials, count, xor, high) - upTo(factorials, count, xor, low-1) + modulo) % modulo)
}
