package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

const modulo = 998_244_353

func main() {
	depth, most, wanted := shared.ReadTriple()
	size := 1

	for size <= max(most, wanted) {
		size *= 2
	}

	field := shared.NewSeries(2*size, modulo)
	// The ways for one string of a level by the largest number of the strings under it.
	ways := slices.Repeat([]int{1}, most+1)

	for level := 1; level < depth; level++ {
		sum := shared.Sum(ways) % modulo
		both := field.Product(ways, ways, size)
		rest := sum * sum % modulo

		for value := range ways {
			own := both[value]
			ways[value] = (rest + own*(most-value)) % modulo
			rest = (rest - own + modulo) % modulo
		}
	}

	fmt.Println(field.Product(ways, ways, size)[wanted])
}
