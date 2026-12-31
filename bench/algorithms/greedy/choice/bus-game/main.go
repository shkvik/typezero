package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	large, small := shared.ReadPair()
	ways := [][2]int{{2, 2}, {1, 12}, {0, 22}}
	turn := 0

	for {
		order := slices.Clone(ways)

		if turn == 1 {
			slices.Reverse(order)
		}

		own := slices.IndexFunc(order, func(way [2]int) bool { return way[0] <= large && way[1] <= small })

		if own < 0 {
			break
		}

		large -= order[own][0]
		small -= order[own][1]
		turn = 1 - turn
	}
	if turn == 0 {
		fmt.Println("Hanako")
	} else {
		fmt.Println("Ciel")
	}
}
