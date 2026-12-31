package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	for range shared.ReadInt() {
		_, _, days := shared.ReadTriple()
		shows := shared.ReadInts()
		best := days

		for start := 0; start+days <= len(shows); start++ {
			different := map[int]bool{}

			for _, show := range shows[start : start+days] {
				different[show] = true
			}

			best = min(best, len(different))
		}

		fmt.Println(best)
	}
}
