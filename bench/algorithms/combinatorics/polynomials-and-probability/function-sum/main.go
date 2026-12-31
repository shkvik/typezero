package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

type counting struct {
	size, limit int
	factorials  *shared.Factorials
}

func (c counting) powers(value int) []int {
	near := (value%modulo + modulo) % modulo
	result := []int{1}

	for index := range c.size {
		result = append(result, result[index]*near%modulo)
	}

	return result
}

func (c counting) shares(all int, taken, left []int) []int {
	result := make([]int, all+1)

	for count := range result {
		result[count] = c.factorials.Choose(all, count) * taken[count] % modulo * left[all-count] % modulo
	}

	return result
}

// good gives the arrays where a place with the value is good, times the value.
func (c counting) good(value int) int {
	less, more := c.powers(value-1), c.powers(c.limit-value)
	most, least := c.powers(value), c.powers(c.limit-value+1)
	total := 0

	for place := 1; place <= c.size; place++ {
		lower := c.shares(place-1, less, least)
		before := 0

		for count, ways := range c.shares(c.size-place, more, most) {
			total = (total + before*ways) % modulo
			before = (before + shared.At(lower, count)) % modulo
		}
	}

	return total * value % modulo
}

func main() {
	size, limit := shared.ReadPair()
	own := counting{size, limit, shared.NewFactorials(size, modulo)}
	sums := []int{0}

	for value := 1; value <= size+2; value++ {
		sums = append(sums, (sums[value-1]+own.good(value))%modulo)
	}
	if limit < len(sums) {
		fmt.Println(sums[limit])

		return
	}

	// The sum is a polynomial of the limit, so its values in small places are enough.
	result := 0

	for index, above := range sums {
		below := 1

		for other := range sums {
			if other != index {
				above = above * (limit - other) % modulo
				below = below * (index - other + modulo) % modulo
			}
		}

		result = (result + above*shared.Power(below, modulo-2, modulo)) % modulo
	}

	fmt.Println(result)
}
