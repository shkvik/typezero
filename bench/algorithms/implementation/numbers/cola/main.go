package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	liters, halves, ones, twos := numbers[0], numbers[1], numbers[2], numbers[3]
	ways := 0

	for two := 0; two <= twos && 2*two <= liters; two++ {
		rest := liters - 2*two
		least := max(0, rest-halves/2)
		ways += max(0, min(ones, rest)-least+1)
	}

	fmt.Println(ways)
}
