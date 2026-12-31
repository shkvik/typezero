package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func sumsOf(list []int, modulo int) []int {
	sums := []int{0}

	for _, number := range list {
		for _, sum := range sums {
			sums = append(sums, (sum+number)%modulo)
		}
	}

	slices.Sort(sums)

	return sums
}

func main() {
	_, modulo := shared.ReadPair()
	numbers := shared.ReadInts()
	half := len(numbers) / 2
	first, second := sumsOf(numbers[:half], modulo), sumsOf(numbers[half:], modulo)
	place := len(second) - 1
	best := first[len(first)-1] + second[place] - modulo

	for _, own := range first {
		for place > 0 && own+second[place] >= modulo {
			place--
		}
		if own+second[place] < modulo {
			best = max(best, own+second[place])
		}
	}

	fmt.Println(best)
}
