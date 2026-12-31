package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	scores := shared.ReadInts()
	total := 0

	for _, score := range scores {
		total += score
	}

	isPossible := false

	for mask := range 64 {
		players, team := 0, 0

		for index, score := range scores {
			if mask>>index&1 == 1 {
				players++
				team += score
			}
		}

		isPossible = isPossible || players == 3 && 2*team == total
	}
	if isPossible {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
