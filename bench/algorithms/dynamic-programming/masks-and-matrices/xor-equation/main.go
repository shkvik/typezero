package main

import (
	"algorithms/shared"
	"fmt"
	"math/bits"
)

func pairs(sum, xor int) int {
	both := sum - xor

	if both < 0 || both%2 == 1 || both/2&xor != 0 {
		return 0
	}

	count := 1 << bits.OnesCount(uint(xor))

	if both == 0 {
		count -= 2
	}

	return count
}

func main() {
	fmt.Println(pairs(shared.ReadPair()))
}
