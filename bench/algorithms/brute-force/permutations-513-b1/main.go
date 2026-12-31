package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	size, rank := shared.ReadPair()
	left, right := []int{}, []int{}
	rest := rank - 1

	for number := 1; number < size; number++ {
		half := 1 << (size - number - 1)

		if rest < half {
			left = append(left, number)
		} else {
			right = append(right, number)
			rest -= half
		}
	}

	slices.Reverse(right)

	for _, number := range slices.Concat(left, []int{size}, right) {
		fmt.Print(number, " ")
	}
}
