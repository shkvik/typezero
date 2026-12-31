package main

import (
	"algorithms/shared"
	"fmt"
	"math/bits"
)

const modulo = 1_000_000_007

// paths has for each number of visits a matrix from one set of the last planets to another.
type paths struct {
	depth, masks int
	cells        []int
}

func newPaths(depth, masks int) paths {
	return paths{depth, masks, make([]int, depth*masks*masks)}
}

func (p paths) row(visits, from int) []int {
	start := (visits*p.masks + from) * p.masks

	return p.cells[start : start+p.masks]
}

func (p paths) times(other paths) paths {
	result := newPaths(p.depth, p.masks)

	for first := range p.depth {
		for from := range p.masks {
			for middle, value := range p.row(first, from) {
				if value == 0 {
					continue
				}

				for second := range p.depth - first {
					goal := result.row(first+second, from)

					for column, own := range other.row(second, middle) {
						goal[column] = (goal[column] + value*own) % modulo
					}
				}
			}
		}
	}

	return result
}

func main() {
	planets, visits, reach := shared.ReadTriple()
	masks := 1 << reach
	square, result := newPaths(visits+1, masks), newPaths(visits+1, masks)

	for mask := range masks {
		moved := mask << 1 & (masks - 1)
		result.row(0, mask)[mask] = 1
		square.row(0, mask)[moved]++
		square.row(1, mask)[moved|1] += bits.OnesCount(uint(mask)) + 1
	}

	for left := planets; left > 0; left /= 2 {
		if left%2 == 1 {
			result = result.times(square)
		}

		square = square.times(square)
	}

	fmt.Println(shared.Sum(result.row(visits, 0)) % modulo)
}
