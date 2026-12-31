package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	size, sum, whole := shared.ReadTriple()
	answer := 0

	for bit := range 20 {
		own := 1 << bit

		if size%2 == 0 || whole&own == 0 || sum < own {
			continue
		}

		rest, taken := whole^own, sum-own
		// All the parts of the other bits: the choice is odd if the bits of one number are inside the other.
		for part := rest; ; part = (part - 1) & rest {
			if taken&^(size*(part|own)-own) == 0 {
				answer ^= own
			}
			if part == 0 {
				break
			}
		}
	}

	fmt.Println(answer)
}
