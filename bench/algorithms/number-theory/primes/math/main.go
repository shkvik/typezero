package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	rest := shared.ReadInt()
	product := 1
	counts := []int{}

	for factor := 2; factor <= rest; factor++ {
		count := 0

		for rest%factor == 0 {
			rest /= factor
			count++
		}
		if count > 0 {
			product *= factor
			counts = append(counts, count)
		}
	}
	if len(counts) == 0 {
		fmt.Println(1, 0)

		return
	}

	steps, whole := 0, 1

	for whole < slices.Max(counts) {
		whole *= 2
		steps++
	}
	if slices.Min(counts) < whole {
		steps++
	}

	fmt.Println(product, steps)
}
