package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func digitSum(value int) int {
	sum := 0

	for ; value > 0; value /= 10 {
		sum += value % 10
	}

	return sum
}

func main() {
	a, b, c := shared.ReadTriple()
	found := []int{}

	for sum := 1; sum <= 81; sum++ {
		value := b

		for range a {
			value *= sum
		}

		value += c

		if value > 0 && value < 1_000_000_000 && digitSum(value) == sum {
			found = append(found, value)
		}
	}

	slices.Sort(found)
	fmt.Println(len(found))

	for _, value := range found {
		fmt.Print(value, " ")
	}

	fmt.Println()
}
