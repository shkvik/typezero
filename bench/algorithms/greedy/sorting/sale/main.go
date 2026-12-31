package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	_, most := shared.ReadPair()
	prices := shared.ReadInts()
	slices.Sort(prices)
	sum := 0

	for _, price := range prices[:most] {
		sum -= min(0, price)
	}

	fmt.Println(sum)
}
