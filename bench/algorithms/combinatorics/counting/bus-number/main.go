package main

import (
	"algorithms/shared"
	"fmt"
)

func factorial(count int) int {
	result := 1

	for factor := 2; factor <= count; factor++ {
		result *= factor
	}

	return result
}

func orders(taken []int) int {
	result := factorial(shared.Sum(taken))

	for _, count := range taken {
		result /= factorial(count)
	}

	return result
}

func variants(counts, taken []int) int {
	if len(taken) == 10 {
		result := orders(taken)

		if taken[0] > 0 {
			taken[0]--
			result -= orders(taken)
			taken[0]++
		}

		return result
	}

	most := counts[len(taken)]
	total := 0

	for count := min(1, most); count <= most; count++ {
		total += variants(counts, append(taken, count))
	}

	return total
}

func main() {
	counts := make([]int, 10)

	for _, digit := range shared.ReadText() {
		counts[digit-'0']++
	}

	fmt.Println(variants(counts, []int{}))
}
