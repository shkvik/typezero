package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func share(prime, most int) int {
	count := 0

	for left := most / prime; left > 0; left /= prime {
		count += left
	}

	return shared.Power(prime, count, modulo)
}

func main() {
	rest, most := shared.ReadPair()
	answer := 1

	for factor := 2; factor*factor <= rest; factor++ {
		if rest%factor != 0 {
			continue
		}

		answer = answer * share(factor, most) % modulo

		for rest%factor == 0 {
			rest /= factor
		}
	}
	if rest > 1 {
		answer = answer * share(rest, most) % modulo
	}

	fmt.Println(answer)
}
