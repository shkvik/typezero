package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	size, modulo := shared.ReadPair()
	factorials := shared.NewFactorials(3*size, modulo)
	one, two := factorials.Of(size), factorials.Of(2*size)
	side := factorials.Choose(2*size, size) * one % modulo * two % modulo
	cube := one * one % modulo * one % modulo
	both := 0

	for middle := 0; middle <= size; middle++ {
		chosen := factorials.Choose(size, middle)
		both = (both + chosen*chosen%modulo*factorials.Choose(2*size-middle, size)) % modulo
	}

	second := 2*side - both*cube%modulo
	first := 2*two - one
	total := (3*factorials.Of(3*size) - second - first - 1) % modulo
	fmt.Println((total + modulo) % modulo)
}
