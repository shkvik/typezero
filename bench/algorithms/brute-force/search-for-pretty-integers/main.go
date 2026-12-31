package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	shared.ReadPair()
	first, second := shared.ReadInts(), shared.ReadInts()
	slices.Sort(first)
	slices.Sort(second)

	for _, digit := range first {
		if slices.Contains(second, digit) {
			fmt.Println(digit)

			return
		}
	}

	fmt.Println(min(first[0], second[0])*10 + max(first[0], second[0]))
}
