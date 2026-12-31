package main

import (
	"algorithms/shared"
	"fmt"
)

func floor(value, divisor int) int {
	if value%divisor < 0 {
		return value/divisor - 1
	}

	return value / divisor
}

func main() {
	divisor, from, to := shared.ReadTriple()
	fmt.Println(floor(to, divisor) - floor(from-1, divisor))
}
