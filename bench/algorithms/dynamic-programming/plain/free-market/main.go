package main

import (
	"algorithms/shared"
	"fmt"
	"maps"
	"slices"
)

func main() {
	_, justice := shared.ReadPair()
	sums := map[int]bool{0: true}

	for _, price := range shared.ReadInts() {
		for _, sum := range slices.Collect(maps.Keys(sums)) {
			sums[sum+price] = true
		}
	}

	sorted := slices.Sorted(maps.Keys(sums))
	price, days := 0, 0

	for {
		// The most expensive set that can be had for the one of today.
		place, _ := slices.BinarySearch(sorted, price+justice+1)

		if sorted[place-1] == price {
			break
		}

		price = sorted[place-1]
		days++
	}

	fmt.Println(price, days)
}
