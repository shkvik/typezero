package main

import (
	"algorithms/shared"
	"cmp"
	"fmt"
	"slices"
)

type team struct{ solved, penalty int }

func main() {
	count, place := shared.ReadPair()
	teams := make([]team, count)

	for index := range teams {
		teams[index].solved, teams[index].penalty = shared.ReadPair()
	}

	slices.SortFunc(teams, func(a, b team) int { return cmp.Or(b.solved-a.solved, a.penalty-b.penalty) })
	same := 0

	for _, own := range teams {
		if own == teams[place-1] {
			same++
		}
	}

	fmt.Println(same)
}
