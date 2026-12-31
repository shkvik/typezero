package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

// counting finds the permutations by the number of steps as a polynomial, from its values in many points.
type counting struct {
	size, degree int
	inverses     []int
}

func newCounting(size int) counting {
	degree := size * (size + 1) / 2
	inverses := []int{0, 1}

	for index := 2; index <= degree+1; index++ {
		inverses = append(inverses, (modulo-modulo/index)*inverses[modulo%index]%modulo)
	}

	return counting{size, degree, inverses}
}

func (c counting) atLeast(limit int) int {
	if limit > c.degree {
		return 0
	}

	product := c.product()
	scale := 1

	for _, own := range c.inverses[1 : c.degree+1] {
		scale = scale * own % modulo
	}
	if c.degree%2 == 1 {
		scale = modulo - scale
	}

	total := 0

	for point := 0; point <= c.degree; point++ {
		coefficient, sum := 0, 0

		for place := c.degree + 1; place > limit; place-- {
			coefficient = (product[place] + point*coefficient) % modulo
			sum += coefficient
		}

		total = (total + sum%modulo*scale%modulo*c.valueAt(point)) % modulo
		scale = scale * (c.degree - point) % modulo * c.inverses[point+1] % modulo
		scale = (modulo - scale) % modulo
	}

	return total
}

// product gives the product of x - point for all the points.
func (c counting) product() []int {
	product := []int{1}

	for point := 0; point <= c.degree; point++ {
		before := 0

		for index, value := range product {
			product[index] = (before + (modulo-point)*value) % modulo
			before = value
		}

		product = append(product, before)
	}

	return product
}

func (c counting) valueAt(point int) int {
	values := []int{1}
	powered, factorial := 1, 1

	for size := 1; size <= c.size; size++ {
		sum := 0

		for left := range size {
			sum += values[left] * values[size-1-left]

			if sum >= 8_000_000_000_000_000_000 {
				sum %= modulo
			}
		}

		powered = powered * point % modulo
		factorial = factorial * size % modulo
		values = append(values, sum%modulo*powered%modulo*c.inverses[size]%modulo)
	}

	return values[c.size] * factorial % modulo
}

func main() {
	size, limit := shared.ReadPair()
	fmt.Println(newCounting(size).atLeast(limit))
}
