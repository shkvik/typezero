package main

import (
	"algorithms/shared"
	"fmt"
)

func moves(first, second, wanted int) int {
	low, high := min(first, second), max(first, second)

	if high >= wanted {
		return 0
	}
	if high <= 0 {
		return -1
	}

	count := 0

	if low < 0 {
		count = (high - 1 - low) / high
		low += count * high
	}

	for max(low, high) < wanted {
		if low < high {
			low += high
		} else {
			high += low
		}

		count++
	}

	return count
}

func main() {
	fmt.Println(moves(shared.ReadTriple()))
}
