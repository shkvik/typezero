package main

import (
	"algorithms/shared"
	"fmt"
	"math"
)

func main() {
	_, girl, money := shared.ReadTriple()
	best := math.MaxInt

	for index, price := range shared.ReadInts() {
		if price > 0 && price <= money {
			best = min(best, shared.Abs(index+1-girl)*10)
		}
	}

	fmt.Println(best)
}
