package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	first, second := shared.ReadPair()
	unit, b := 1, 0

	for first > 0 || second > 0 {
		b += (second%3 - first%3 + 3) % 3 * unit
		first /= 3
		second /= 3
		unit *= 3
	}

	fmt.Println(b)
}
