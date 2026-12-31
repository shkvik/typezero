package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	shared.ReadInt()
	sum, decider := 0, 0

	for _, slice := range slices.Backward(shared.ReadInts()) {
		decider = max(decider, slice+sum-decider)
		sum += slice
	}

	fmt.Println(sum-decider, decider)
}
