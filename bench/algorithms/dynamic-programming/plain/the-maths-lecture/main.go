package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	length, divisor, modulo := shared.ReadTriple()
	// The ends of numbers by their rests, while no end is divisible.
	states := make([]int, divisor)
	states[0] = 1 % modulo
	shift, answer := 1%divisor, 0

	for place := 1; place <= length; place++ {
		rest, free := length-place, 1

		if rest > 0 {
			free = 9 * shared.Power(10, rest-1, modulo) % modulo
		}

		next := make([]int, divisor)

		for digit := range 10 {
			for before, ways := range states {
				after := (before + digit*shift) % divisor

				if after != 0 || before == 0 && digit == 0 {
					next[after] = (next[after] + ways) % modulo
				} else if rest > 0 || digit > 0 {
					answer = (answer + ways*free) % modulo
				}
			}
		}

		states = next
		shift = shift * 10 % divisor
	}

	fmt.Println(answer % modulo)
}
