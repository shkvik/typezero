package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func powersOf(base, high int) []int {
	list := []int{1}

	for last := 1; last <= high/base; {
		last *= base
		list = append(list, last)
	}

	return list
}

func main() {
	numbers := shared.ReadInts()
	x, y, low, high := numbers[0], numbers[1], numbers[2], numbers[3]
	unlucky := []int{low - 1, high + 1}

	for _, first := range powersOf(x, high) {
		for _, second := range powersOf(y, high) {
			if year := first + second; year >= low && year <= high {
				unlucky = append(unlucky, year)
			}
		}
	}

	slices.Sort(unlucky)
	best := 0

	for index := 1; index < len(unlucky); index++ {
		best = max(best, unlucky[index]-unlucky[index-1]-1)
	}

	fmt.Println(best)
}
