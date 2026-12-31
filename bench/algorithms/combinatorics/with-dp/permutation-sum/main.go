package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

// count gives the ways to choose the second permutation when the first one is in order.
func count(size, row, columns, sums int) int {
	if row == size {
		return 1
	}

	total := 0

	for column := range size {
		place := 1 << ((row + column) % size)

		if columns>>column&1 == 0 && sums&place == 0 {
			total += count(size, row+1, columns|1<<column, sums|place)
		}
	}

	return total
}

func main() {
	size := shared.ReadInt()

	if size%2 == 0 {
		fmt.Println(0)

		return
	}

	result := count(size, 1, 1, 1) * size

	for factor := 1; factor <= size; factor++ {
		result = result * factor % modulo
	}

	fmt.Println(result)
}
