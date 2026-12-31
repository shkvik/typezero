package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	_, length := shared.ReadPair()
	first, second := shared.ReadInts(), shared.ReadInts()

	for shift := range length {
		moved := make([]int, len(second))

		for index, place := range second {
			moved[index] = (place + shift) % length
		}

		slices.Sort(moved)

		if slices.Equal(moved, first) {
			fmt.Println("YES")

			return
		}
	}

	fmt.Println("NO")
}
