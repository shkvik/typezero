package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	size, modulo := shared.ReadPair()
	blocks := []int{0}
	diagonals := make([]int, 2*size+2)
	sums := make([]int, size+2)
	two := 1

	for length := 1; length <= size; length++ {
		if length >= 2 {
			place := length - 2
			sums[place] = (shared.At(sums, place-1) + diagonals[place]) % modulo
		}

		broken := 0

		for last := 1; length-2*last-1 > 0; last++ {
			own := blocks[last] * sums[length-2*last-1] % modulo
			broken += own
			diagonals[length+last] += own
		}
		if length > 2 {
			two = two * 2 % modulo
		}

		own := ((two-broken)%modulo + modulo) % modulo
		blocks = append(blocks, own)
		diagonals[2*length] += own
	}

	fmt.Println(blocks[size])
}
