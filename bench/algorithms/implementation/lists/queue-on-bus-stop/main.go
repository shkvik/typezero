package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	_, seats := shared.ReadPair()
	buses, taken := 1, 0

	for _, group := range shared.ReadInts() {
		if taken+group > seats {
			buses++
			taken = 0
		}

		taken += group
	}

	fmt.Println(buses)
}
