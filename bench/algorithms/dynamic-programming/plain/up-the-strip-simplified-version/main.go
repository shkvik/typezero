package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	size, modulo := shared.ReadPair()
	sums := make([]int, size+2)
	sums[size] = 1
	ways := 1

	for cell := size - 1; cell >= 1; cell-- {
		ways = sums[cell+1]

		for factor := 2; factor*cell <= size; factor++ {
			ways += sums[factor*cell] - sums[min(size, factor*cell+factor-1)+1]
		}

		ways = (ways%modulo + modulo) % modulo
		sums[cell] = (sums[cell+1] + ways) % modulo
	}

	fmt.Println(ways)
}
