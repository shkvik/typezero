package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	_, left := shared.ReadPair()
	numbers := shared.ReadInts()
	prices := []int{}
	balance := 0

	for index := 1; index < len(numbers); index++ {
		balance += 1 - numbers[index-1]%2*2

		if balance == 0 {
			prices = append(prices, shared.Abs(numbers[index]-numbers[index-1]))
		}
	}

	slices.Sort(prices)
	cuts := 0

	for cuts < len(prices) && prices[cuts] <= left {
		left -= prices[cuts]
		cuts++
	}

	fmt.Println(cuts)
}
