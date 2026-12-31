package main

import (
	"algorithms/shared"
	"fmt"
)

func isDistinct(number int) bool {
	used := 0

	for ; number > 0; number /= 10 {
		bit := 1 << (number % 10)

		if used&bit != 0 {
			return false
		}

		used |= bit
	}

	return true
}

func main() {
	from, to := shared.ReadPair()

	for number := from; number <= to; number++ {
		if isDistinct(number) {
			fmt.Println(number)

			return
		}
	}

	fmt.Println(-1)
}
