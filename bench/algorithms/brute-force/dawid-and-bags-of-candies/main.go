package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	bags := shared.ReadInts()
	total := bags[0] + bags[1] + bags[2] + bags[3]
	canShare := false

	for mask := range 16 {
		part := 0

		for index, bag := range bags {
			part += mask >> index & 1 * bag
		}

		canShare = canShare || 2*part == total
	}
	if canShare {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
