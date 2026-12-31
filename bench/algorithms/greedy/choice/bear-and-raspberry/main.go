package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	_, rent := shared.ReadPair()
	prices := shared.ReadInts()
	best := 0

	for day := 1; day < len(prices); day++ {
		best = max(best, prices[day-1]-prices[day]-rent)
	}

	fmt.Println(best)
}
