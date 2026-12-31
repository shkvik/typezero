package main

import (
	"algorithms/shared"
	"fmt"
)

func diagonals(size int) int {
	count := 0

	for length := 2; length <= size; length += 2 {
		count += size - length + 1
	}

	return count
}

func main() {
	width, height := shared.ReadPair()
	fmt.Println(diagonals(width) * diagonals(height))
}
