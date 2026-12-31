package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func factors(value int) []int {
	result := []int{}
	left := value

	for factor := 2; factor*factor <= left; factor++ {
		if left%factor == 0 {
			result = append(result, factor)
		}

		for left%factor == 0 {
			left /= factor
		}
	}
	if left > 1 {
		result = append(result, left)
	}

	return result
}

func largest(length, limit int) int {
	prime := length + 1

	if factors(prime)[0] != prime {
		return -1
	}

	parts := factors(length)

	for base := limit - 1; base > 1; base-- {
		isShort := func(part int) bool { return shared.Power(base, length/part, prime) == 1 }

		if base%prime != 0 && !slices.ContainsFunc(parts, isShort) {
			return base
		}
	}

	return -1
}

func main() {
	fmt.Println(largest(shared.ReadPair()))
}
