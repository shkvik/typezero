package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

const modulo = 1_000_003

// product gives the even or the odd coefficients of a product.
func product(one, other []int, shift int) []int {
	result := make([]int, (len(one)+len(other))/2)

	for first, own := range one {
		for second := (first + shift) % 2; second < len(other); second += 2 {
			place := (first + second) / 2
			result[place] = (result[place] + own*other[second]) % modulo
		}
	}

	return result
}

func main() {
	width, widest, highest := shared.ReadTriple()
	// The walls of each width are a fraction of two polynomials.
	upper, lower, ways := []int{1}, []int{1}, 1

	for range widest + 1 {
		lower = append(lower, modulo-ways)
		ways = ways * highest % modulo
	}

	for left := width + 1; left > 0; left /= 2 {
		mirror := slices.Clone(lower)

		for index := 1; index < len(mirror); index += 2 {
			mirror[index] = modulo - mirror[index]
		}

		upper = product(upper, mirror, left%2)
		lower = product(lower, mirror, 0)
	}

	fmt.Println(upper[0] * shared.Power(lower[0], modulo-2, modulo) % modulo)
}
