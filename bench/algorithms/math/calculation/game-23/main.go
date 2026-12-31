package main

import (
	"algorithms/shared"
	"fmt"
)

func movesTo(from, to int) int {
	if from == to {
		return 0
	}
	if from > to {
		return -1
	}

	for _, factor := range []int{2, 3} {
		if moves := movesTo(from*factor, to); moves >= 0 {
			return moves + 1
		}
	}

	return -1
}

func main() {
	fmt.Println(movesTo(shared.ReadPair()))
}
