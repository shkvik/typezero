package main

import (
	"algorithms/shared"
	"fmt"
	"math/bits"
)

func fewest(number, shift int) int {
	for count := 1; count <= 100; count++ {
		rest := number - count*shift

		if rest >= count && bits.OnesCount(uint(rest)) <= count {
			return count
		}
	}

	return -1
}

func main() {
	fmt.Println(fewest(shared.ReadPair()))
}
