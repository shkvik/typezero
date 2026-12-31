package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func primesOf(rest int) []int {
	primes := []int{}

	for factor := 2; factor*factor <= rest; factor++ {
		if rest%factor == 0 {
			primes = append(primes, factor)
		}

		for rest%factor == 0 {
			rest /= factor
		}
	}
	if rest > 1 {
		primes = append(primes, rest)
	}

	return primes
}

func main() {
	divisor, sum := shared.ReadPair()

	if sum%divisor != 0 {
		fmt.Println(0)

		return
	}

	whole := sum / divisor
	primes := primesOf(whole)
	total := 0

	for mask := range 1 << len(primes) {
		part, sign := 1, 1

		for index, prime := range primes {
			if mask>>index&1 == 1 {
				part *= prime
				sign = -sign
			}
		}

		total += sign * shared.Power(2, whole/part-1, modulo)
	}

	fmt.Println((total%modulo + modulo) % modulo)
}
