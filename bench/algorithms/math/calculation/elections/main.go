package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	students := shared.ReadInt()
	votes := shared.ReadInts()
	total := 0

	for _, vote := range votes {
		total += vote
	}

	fmt.Println(max(slices.Max(votes), 2*total/students+1))
}
