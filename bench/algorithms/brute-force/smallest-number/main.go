package main

import (
	"algorithms/shared"
	"fmt"
	"math"
	"slices"
)

func smallest(numbers []int, signs []string) int {
	if len(signs) == 0 {
		return numbers[0]
	}

	best := math.MaxInt

	for i, one := range numbers {
		for j := i + 1; j < len(numbers); j++ {
			rest := slices.Concat(numbers[:i], numbers[i+1:j], numbers[j+1:])

			if signs[0] == "+" {
				rest = append(rest, one+numbers[j])
			} else {
				rest = append(rest, one*numbers[j])
			}

			best = min(best, smallest(rest, signs[1:]))
		}
	}

	return best
}

func main() {
	fmt.Println(smallest(shared.ReadInts(), shared.ReadWords()))
}
