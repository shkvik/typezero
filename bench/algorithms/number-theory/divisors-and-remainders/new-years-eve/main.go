package main

import (
	"algorithms/shared"
	"fmt"
	"math/bits"
)

func main() {
	candies, taken := shared.ReadPair()

	if taken > 1 {
		candies = 1<<bits.Len(uint(candies)) - 1
	}

	fmt.Println(candies)
}
