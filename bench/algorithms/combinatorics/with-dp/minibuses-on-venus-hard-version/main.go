package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	digits, base, modulo := shared.ReadTriple()
	share := shared.Power(base, modulo-2, modulo)
	sign := 1 - 2*(digits%2)
	all := shared.Power(base, digits, modulo)
	turn := ((2-digits%base)%base + base) % base
	// The sums that are divisible get all the ones but one, the others lose one.
	extra := func(half, size int) int {
		if turn*half%size == 0 {
			return size - 1
		}

		return -1
	}

	total := 0

	if base%2 == 1 {
		whole := shared.Power(base-1, digits, modulo)

		for half := range base {
			total += whole + sign*extra(half, base)
		}
	} else {
		whole := shared.Power(base-2, digits, modulo)
		twos := sign * shared.Power(2, digits, modulo)

		for half := range base / 2 {
			total = (total + whole + twos*extra(half, base/2) + all) % modulo
		}
	}

	missed := (total%modulo + modulo) % modulo * share % modulo
	fmt.Println((all - missed + modulo) % modulo)
}
