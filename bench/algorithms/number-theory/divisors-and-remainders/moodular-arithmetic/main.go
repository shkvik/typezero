package main

import (
	"algorithms/shared"
	"fmt"
)

// cycles says how many values of the function can be chosen freely.
func cycles(prime, factor int) int {
	if factor <= 1 {
		return prime - 1 + factor
	}

	length := 1

	for value := factor; value != 1; value = value * factor % prime {
		length++
	}

	return (prime - 1) / length
}

func main() {
	prime, factor := shared.ReadPair()
	fmt.Println(shared.Power(prime, cycles(prime, factor), 1_000_000_007))
}
