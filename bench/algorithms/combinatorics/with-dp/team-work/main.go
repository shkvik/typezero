package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	people, degree := shared.ReadPair()
	// The ways to split so many things into so many parts.
	ways := make([]int, degree+1)
	ways[0] = 1

	for row := 1; row <= degree; row++ {
		for parts := row; parts >= 1; parts-- {
			ways[parts] = (ways[parts]*parts + ways[parts-1]) % modulo
		}

		ways[0] = 0
	}

	total, falling := 0, 1

	for parts := 1; parts <= min(people, degree); parts++ {
		falling = falling * (people - parts + 1) % modulo
		total = (total + ways[parts]*falling%modulo*shared.Power(2, people-parts, modulo)) % modulo
	}

	fmt.Println(total)
}
