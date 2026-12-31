package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	count := shared.ReadInt()
	home, guest := make([]int, count), make([]int, count)

	for team := range count {
		home[team], guest[team] = shared.ReadPair()
	}

	games := 0

	for _, own := range home {
		for _, other := range guest {
			if own == other {
				games++
			}
		}
	}

	fmt.Println(games)
}
