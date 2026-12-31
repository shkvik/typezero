package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	number := shared.ReadInt()
	best := 1

	for size := 1; size <= 10; size++ {
		divisor := (1<<size - 1) << (size - 1)

		if number%divisor == 0 {
			best = divisor
		}
	}

	fmt.Println(best)
}
