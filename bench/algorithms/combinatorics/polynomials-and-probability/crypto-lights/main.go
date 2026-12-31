package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	factorials := shared.NewFactorials(100_000, modulo)

	for range shared.ReadInt() {
		lights, gap := shared.ReadPair()
		expected := 1

		for lit := 1; lights-(lit-1)*(gap-1) >= lit; lit++ {
			good := factorials.Choose(lights-(lit-1)*(gap-1), lit)
			expected = (expected + good*shared.Power(factorials.Choose(lights, lit), modulo-2, modulo)) % modulo
		}

		fmt.Println(expected)
	}
}
