package main

import (
	"algorithms/shared"
	"fmt"
	"math"
)

func main() {
	shared.ReadInt()
	total, smallest := 0, math.MaxInt

	for _, value := range shared.ReadInts() {
		total += value

		if value%2 == 1 {
			smallest = min(smallest, value)
		}
	}
	if total%2 == 0 {
		total = max(0, total-smallest)
	}

	fmt.Println(total)
}
