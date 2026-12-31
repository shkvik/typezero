package main

import (
	"algorithms/shared"
	"fmt"
)

func divisor(a, b int) int {
	if b == 0 {
		return a
	}

	return divisor(b, a%b)
}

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

func main() {
	x, y := shared.ReadPair()
	primes := factors(x)
	answer := 0

	for y > 0 {
		common := divisor(x, y)
		x /= common
		y /= common
		step := y

		for _, prime := range primes {
			if x%prime == 0 {
				step = min(step, y%prime)
			}
		}

		answer += step
		y -= step
	}

	fmt.Println(answer)
}
