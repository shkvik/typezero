package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

// product multiplies polynomials where x^split = x^(split - 1) + 1.
func product(one, other []int) []int {
	split := len(one)
	wide := make([]int, 2*split)

	for i, a := range one {
		for j, b := range other {
			wide[i+j] = (wide[i+j] + a*b) % modulo
		}
	}

	for degree := 2*split - 1; degree >= split; degree-- {
		wide[degree-1] = (wide[degree-1] + wide[degree]) % modulo
		wide[degree-split] = (wide[degree-split] + wide[degree]) % modulo
	}

	return wide[:split]
}

func main() {
	space, split := shared.ReadPair()
	square, result := make([]int, split), make([]int, split)
	square[1], result[0] = 1, 1

	for left := space; left > 0; left /= 2 {
		if left%2 == 1 {
			result = product(result, square)
		}

		square = product(square, square)
	}

	fmt.Println(shared.Sum(result) % modulo)
}
