package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

// product adds up two sets of digits modulo the base.
func product(one, other []int, modulo int) []int {
	base := len(one)
	result := make([]int, base)

	for i, a := range one {
		for j, b := range other {
			place := i + j

			if place >= base {
				place -= base
			}

			result[place] = (result[place] + a*b) % modulo
		}
	}

	return result
}

// sums gives the numbers by the sum of their digits, if only some digits are allowed.
func sums(square []int, digits, modulo int) []int {
	result := make([]int, len(square))
	result[0] = 1

	for left := digits; left > 0; left /= 2 {
		if left%2 == 1 {
			result = product(result, square, modulo)
		}

		square = product(square, square, modulo)
	}

	return result
}

func main() {
	digits, base, modulo := shared.ReadTriple()
	allowed, halves := make([]int, base), slices.Repeat([]int{-1}, base)

	for digit := base - 1; digit >= 0; digit-- {
		halves[2*digit%base] = digit

		if 2*digit%base != 0 {
			allowed[digit] = 1
		}
	}

	all := sums(slices.Repeat([]int{1}, base), digits, modulo)
	free := sums(allowed, digits, modulo)
	total := shared.Power(base, digits, modulo)

	for sum, half := range halves {
		if half < 0 {
			total += modulo - all[sum]
		} else {
			total += modulo - free[(sum-digits%base*half%base+base)%base]
		}
	}

	fmt.Println(total % modulo)
}
