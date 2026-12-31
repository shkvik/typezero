package main

import (
	"algorithms/shared"
	"fmt"
	"math"
)

func zerosBy(number, prime, times int) int {
	total := 0

	for left := number / prime; left > 0; left /= prime {
		total += left
	}

	return total / times
}

func main() {
	number, rest := shared.ReadPair()
	answer := math.MaxInt

	for prime := 2; prime*prime <= rest; prime++ {
		times := 0

		for rest%prime == 0 {
			rest /= prime
			times++
		}
		if times > 0 {
			answer = min(answer, zerosBy(number, prime, times))
		}
	}
	if rest > 1 {
		answer = min(answer, zerosBy(number, rest, 1))
	}

	fmt.Println(answer)
}
