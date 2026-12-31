package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	product, base := shared.ReadPair()
	best := product*base + 1

	for rest := 1; rest < base; rest++ {
		if product%rest == 0 {
			best = min(best, product/rest*base+rest)
		}
	}

	fmt.Println(best)
}
