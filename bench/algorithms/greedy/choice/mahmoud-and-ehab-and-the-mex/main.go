package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	_, mex := shared.ReadPair()
	numbers := shared.ReadInts()
	operations := 0

	if slices.Contains(numbers, mex) {
		operations++
	}

	for number := range mex {
		if !slices.Contains(numbers, number) {
			operations++
		}
	}

	fmt.Println(operations)
}
