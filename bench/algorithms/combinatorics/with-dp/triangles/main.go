package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_009

func main() {
	levels := shared.ReadInt()
	half, product, power := 2, 1, 4

	for level := 4; level <= levels; level += 2 {
		product = product * (power - 3 + modulo) % modulo
		power = power * 2 % modulo
		half = (half + 4*product) % modulo
	}

	fmt.Println(2 * (half*half + 1) % modulo)
}
