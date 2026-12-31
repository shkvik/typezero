package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	first, second := shared.ReadPair()
	shared.ReadInt()
	parts := shared.ReadInts()

	if last := len(parts) - 1; last > 0 && parts[last] == 1 {
		parts = parts[:last]
		parts[last-1]++
	}

	own := []int{}

	for second > 0 {
		own = append(own, first/second)
		first, second = second, first%second
	}
	if slices.Equal(own, parts) {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
