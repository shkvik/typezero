package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	count, places, favourite := shared.ReadTriple()

	if count > places {
		fmt.Println(0)

		return
	}

	// The ways to open and close so many intervals up to each place.
	states := make([][]int, count+1)

	for opened := range states {
		states[opened] = make([]int, count+1)
	}

	states[0][0] = 1

	for place := 1; place <= places; place++ {
		for opened := count; opened >= 0; opened-- {
			for closed := opened; closed >= 0; closed-- {
				own := 0

				if opened > 0 {
					own += states[opened-1][closed] + shared.At(states[opened-1], closed-1)
				}
				if place != favourite {
					own += states[opened][closed] + shared.At(states[opened], closed-1)
				}

				states[opened][closed] = own % modulo
			}
		}
	}

	result := states[count][count]

	for factor := 2; factor <= count; factor++ {
		result = result * factor % modulo
	}

	fmt.Println(result)
}
