package main

import (
	"algorithms/shared"
	"fmt"
)

// paths says how many numbers have the value on their paths.
func paths(size, value int) int {
	low, high := value, value|1
	count := 0

	for low <= size {
		count += min(size, high) - low + 1
		low, high = 2*low, 2*high+1
	}

	return count
}

func largest(size, wanted, parity int) int {
	low, high := 0, size/2+1

	for high-low > 1 {
		middle := (low + high) / 2

		if paths(size, 2*middle+parity) >= wanted {
			low = middle
		} else {
			high = middle
		}
	}

	return 2*low + parity
}

func main() {
	size, wanted := shared.ReadPair()
	fmt.Println(max(largest(size, wanted, 0), largest(size, wanted, 1)))
}
