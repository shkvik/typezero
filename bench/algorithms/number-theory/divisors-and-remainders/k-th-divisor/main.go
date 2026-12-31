package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func divisorsOf(value int) []int {
	small, large := []int{}, []int{}

	for divisor := 1; divisor*divisor <= value; divisor++ {
		if value%divisor != 0 {
			continue
		}

		small = append(small, divisor)

		if divisor*divisor != value {
			large = append(large, value/divisor)
		}
	}

	slices.Reverse(large)

	return append(small, large...)
}

func main() {
	value, place := shared.ReadPair()
	divisors := divisorsOf(value)

	if place > len(divisors) {
		fmt.Println(-1)

		return
	}

	fmt.Println(divisors[place-1])
}
