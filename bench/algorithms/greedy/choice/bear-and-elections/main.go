package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	shared.ReadInt()
	votes := shared.ReadInts()
	bribed := 0

	for {
		rival := slices.Index(votes[1:], slices.Max(votes[1:])) + 1

		if votes[0] > votes[rival] {
			break
		}

		votes[rival]--
		votes[0]++
		bribed++
	}

	fmt.Println(bribed)
}
