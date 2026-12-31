package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	price, lowered := shared.ReadPair()
	best := price
	nines := 1

	for range 18 {
		nines *= 10
		candidate := (price+1)/nines*nines - 1

		if candidate < price-lowered || candidate < 0 {
			break
		}

		best = candidate
	}

	fmt.Println(best)
}
