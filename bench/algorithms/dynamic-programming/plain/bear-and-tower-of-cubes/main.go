package main

import (
	"algorithms/shared"
	"fmt"
	"math"
)

func cube(side int) int {
	return side * side * side
}

// build gives the most blocks and the largest volume with them, if the volume is not above the given one.
func build(most int) (int, int) {
	if most == 0 {
		return 0, 0
	}

	side := max(1, int(math.Cbrt(float64(most)))-1)

	for cube(side+1) <= most {
		side++
	}

	blocks, volume := build(most - cube(side))
	volume += cube(side)

	if side > 1 {
		others, whole := build(cube(side) - 1 - cube(side-1))
		whole += cube(side - 1)

		if others > blocks || others == blocks && whole > volume {
			blocks, volume = others, whole
		}
	}

	return blocks + 1, volume
}

func main() {
	fmt.Println(build(shared.ReadInt()))
}
