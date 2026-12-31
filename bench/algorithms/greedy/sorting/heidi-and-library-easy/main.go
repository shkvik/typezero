package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	_, capacity := shared.ReadPair()
	requests := shared.ReadInts()
	shelf := map[int]bool{}
	cost := 0

	for day, book := range requests {
		if shelf[book] {
			continue
		}
		if len(shelf) == capacity {
			farthest, latest := 0, -1

			for other := range shelf {
				next := slices.Index(requests[day:], other)

				if next < 0 {
					next = len(requests)
				}
				if next > latest {
					farthest, latest = other, next
				}
			}

			delete(shelf, farthest)
		}

		shelf[book] = true
		cost++
	}

	fmt.Println(cost)
}
