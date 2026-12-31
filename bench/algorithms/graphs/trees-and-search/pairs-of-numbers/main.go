package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	number := shared.ReadInt()
	best := number - 1

	for other := 1; other < number; other++ {
		a, b, steps := number, other, 0

		for b > 0 {
			steps += a / b
			a, b = b, a%b
		}
		if a == 1 {
			best = min(best, steps-1)
		}
	}

	fmt.Println(best)
}
