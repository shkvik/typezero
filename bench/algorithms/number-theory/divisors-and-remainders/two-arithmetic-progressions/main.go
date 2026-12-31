package main

import (
	"algorithms/shared"
	"fmt"
)

// solve gives the greatest common divisor and the factor of the first number that gives it.
func solve(a, b int) (int, int) {
	factor, next := 1, 0

	for b != 0 {
		share := a / b
		a, b = b, a-share*b
		factor, next = next, factor-share*next
	}

	return a, factor
}

func count(numbers []int) int {
	step, start := numbers[0], numbers[1]
	otherStep, otherStart := numbers[2], numbers[3]
	common, factor := solve(step, otherStep)
	difference := otherStart - start

	if difference%common != 0 {
		return 0
	}

	modulo := otherStep / common
	shift := (difference/common%modulo + modulo) % modulo
	turned := (factor%modulo + modulo) % modulo
	whole := step * modulo
	first := start + step*(shift*turned%modulo)
	from, to := max(numbers[4], start, otherStart), numbers[5]

	if first < from {
		first += (from - first + whole - 1) / whole * whole
	}
	if first > to {
		return 0
	}

	return (to-first)/whole + 1
}

func main() {
	fmt.Println(count(shared.ReadInts()))
}
