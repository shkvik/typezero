package main

import (
	"algorithms/shared"
	"fmt"
	"math/bits"
)

func choose(all, taken int) int {
	if taken < 0 || taken > all {
		return 0
	}

	ways := 1

	for index := 1; index <= taken; index++ {
		ways = ways * (all - index + 1) / index
	}

	return ways
}

// numbers counts the numbers up to the limit whose successors have so many ones.
func numbers(limit, ones int) int {
	end := limit + 2
	count := 0

	for bit := 42; bit >= 0; bit-- {
		if end>>bit&1 == 1 {
			count += choose(bit, ones)
			ones--
		}
	}

	return count
}

func main() {
	limit, sum := shared.ReadPair()

	if bits.OnesCount(uint(sum)) != 1 {
		fmt.Println(0)

		return
	}

	count := numbers(limit, bits.TrailingZeros(uint(sum))+1)

	if sum == 1 {
		count--
	}

	fmt.Println(count)
}
