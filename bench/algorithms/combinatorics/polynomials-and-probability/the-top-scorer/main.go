package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

// below gives the ways to give a total to some players so that everyone is below the bound.
func below(factorials *shared.Factorials, total, count, bound int) int {
	if count == 0 {
		if total == 0 {
			return 1
		}

		return 0
	}

	ways := 0

	for over := 0; over <= count && over*bound <= total; over++ {
		left := total - over*bound + count - 1
		term := factorials.Choose(count, over) * factorials.Choose(left, count-1) % modulo

		if over%2 == 1 {
			term = modulo - term
		}

		ways += term
	}

	return ways % modulo
}

func main() {
	players, sum, least := shared.ReadTriple()
	factorials := shared.NewFactorials(sum+players+1, modulo)
	wins := 0

	for score := least; score <= sum; score++ {
		for top := 1; top <= players && top*score <= sum; top++ {
			ways := below(factorials, sum-top*score, players-top, score)
			share := factorials.Choose(players-1, top-1) * shared.Power(top, modulo-2, modulo) % modulo
			wins = (wins + ways*share) % modulo
		}
	}

	all := factorials.Choose(sum-least+players-1, players-1)
	fmt.Println(wins * shared.Power(all, modulo-2, modulo) % modulo)
}
