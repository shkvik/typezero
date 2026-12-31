package main

import (
	"algorithms/shared"
	"fmt"
)

func common(a, b int) int {
	if b == 0 {
		return a
	}

	return common(b, a%b)
}

func main() {
	number, zeroes := shared.ReadPair()
	unit := 1

	for range zeroes {
		unit *= 10
	}

	fmt.Println(number / common(number, unit) * unit)
}
