package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	size, most := shared.ReadPair()
	// The permutations that move all of some numbers, by the number of swaps they need.
	moved := make([][]int, 2*most+1)

	for count := range moved {
		moved[count] = make([]int, most+1)
	}

	moved[0][0] = 1
	choices := []int{1}

	for count := 1; count <= 2*most; count++ {
		next := choices[count-1] * max(0, size-count+1) % modulo
		choices = append(choices, next*shared.Power(count, modulo-2, modulo)%modulo)

		for swaps := 1; swaps <= most; swaps++ {
			sum := moved[count-1][swaps-1]

			if count >= 2 {
				sum += moved[count-2][swaps-1]
			}

			moved[count][swaps] = (count - 1) * (sum % modulo) % modulo
		}
	}

	exact := []int{}

	for swaps := 0; swaps <= most; swaps++ {
		total := shared.At(exact, swaps-2)

		for count, ways := range choices {
			total = (total + ways*moved[count][swaps]) % modulo
		}

		exact = append(exact, total)
	}

	for _, value := range exact[1:] {
		fmt.Print(value, " ")
	}
}
