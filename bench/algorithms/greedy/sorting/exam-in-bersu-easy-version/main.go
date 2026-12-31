package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	_, total := shared.ReadPair()
	times := shared.ReadInts()

	for index := range times {
		before := slices.Clone(times[:index])
		slices.Sort(before)
		sum, count := shared.Sum(times[:index+1]), 0

		for sum > total {
			count++
			sum -= before[index-count]
		}

		fmt.Print(count, " ")
	}
}
