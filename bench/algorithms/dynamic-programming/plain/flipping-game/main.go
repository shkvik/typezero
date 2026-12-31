package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadInt()
	cells := shared.ReadInts()
	best := 0

	for from := range cells {
		for to := from; to < len(cells); to++ {
			ones := 0

			for index, cell := range cells {
				if (cell == 1) != (index >= from && index <= to) {
					ones++
				}
			}

			best = max(best, ones)
		}
	}

	fmt.Println(best)
}
