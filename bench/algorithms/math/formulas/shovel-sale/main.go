package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shovels := shared.ReadInt()
	most := 2*shovels - 1
	unit := 1

	for unit*10-1 <= most {
		unit *= 10
	}

	pairs := 0

	if unit == 1 {
		pairs = shovels * (shovels - 1) / 2
	} else {
		for sum := unit - 1; sum <= most; sum += unit {
			high := min(shovels, sum-1)
			low := sum/2 + 1
			pairs += max(0, high-low+1)
		}
	}

	fmt.Println(pairs)
}
