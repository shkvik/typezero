package main

import (
	"algorithms/shared"
	"fmt"
)

func common(a, b int) int {
	if b == 0 {
		return a
	}

	return common(b, a%b)
}

// choices gives the ways to choose some of the bears modulo 2^32: the divisors are taken out before.
func choices(bears, taken int) uint32 {
	factors := make([]int, taken)

	for index := range factors {
		factors[index] = bears - index
	}

	for divisor := 2; divisor <= taken; divisor++ {
		rest := divisor

		for index, factor := range factors {
			own := common(factor, rest)
			factors[index] /= own
			rest /= own
		}
	}

	value := uint32(1)

	for _, factor := range factors {
		value *= uint32(factor)
	}

	return value
}

func main() {
	bears, places, scenarios := shared.ReadTriple()
	ways := make([]uint32, min(places, bears-1)+1)

	for taken := range ways {
		ways[taken] = choices(bears, taken)
	}

	answer := uint32(0)

	for nights := uint32(1); nights <= uint32(scenarios); nights++ {
		barrels := uint32(0)

		for taken := len(ways) - 1; taken >= 0; taken-- {
			barrels = barrels*nights + ways[taken]
		}

		answer ^= barrels * nights
	}

	fmt.Println(answer)
}
