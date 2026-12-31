package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	vertices := shared.ReadInt()
	whole := 1

	for whole <= vertices {
		whole *= 2
	}

	field := shared.NewSeries(2*whole, modulo)
	// Newton's method for the series C with exp(C) = 2C + 1 - x: each step doubles the known terms.
	known := []int{0, 1}

	for size := 4; size <= whole; size *= 2 {
		known = append(known, make([]int, size/2)...)
		grown := field.Exponent(known, size)
		over := make([]int, size)
		under := make([]int, size)

		for index, value := range grown {
			over[index] = 2*known[index] - value + 2*modulo
			under[index] = (modulo - value) % modulo
		}

		over[0]++
		over[1]--
		under[0] = 1

		for index := range over {
			over[index] %= modulo
		}

		for index, value := range field.Product(over, field.Inverse(under, size), size) {
			known[index] = (known[index] - value + modulo) % modulo
		}
	}

	answer := 2 * known[vertices] % modulo

	for index := 2; index <= vertices; index++ {
		answer = answer * index % modulo
	}

	fmt.Println((answer - 2 + modulo) % modulo)
}
