package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

// upTo gives the lines where no run of a color is longer than the given one, for the first color fixed.
func upTo(size, most int) int {
	ways := []int{1}

	for length := 1; length <= size; length++ {
		ways = append(ways, shared.Sum(ways[length-min(most, length):])%modulo)
	}

	return ways[size]
}

func main() {
	size, limit := shared.ReadPair()
	counts := []int{0}
	before := 0

	for most := 1; most <= size; most++ {
		own := upTo(size, most)
		counts = append(counts, (own-before+modulo)%modulo)
		before = own
	}

	total := 0

	for row := 1; row <= size; row++ {
		for column := 1; column <= size && row*column < limit; column++ {
			total = (total + counts[row]*counts[column]) % modulo
		}
	}

	fmt.Println(2 * total % modulo)
}
