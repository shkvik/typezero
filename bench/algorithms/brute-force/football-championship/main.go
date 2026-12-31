package main

import (
	"algorithms/shared"
	"cmp"
	"fmt"
	"slices"
	"strconv"
	"strings"
)

const own = "BERLAND"

type team struct {
	name                              string
	games, points, difference, scored int
}

func play(teams []team, name string, scored, missed int) []team {
	index := slices.IndexFunc(teams, func(other team) bool { return other.name == name })

	if index < 0 {
		index = len(teams)
		teams = append(teams, team{name: name})
	}

	now := &teams[index]
	now.games++

	if scored > missed {
		now.points += 3
	} else if scored == missed {
		now.points++
	}

	now.difference += scored - missed
	now.scored += scored

	return teams
}

func isEnough(teams []team, rival string, scored, missed int) bool {
	results := play(slices.Clone(teams), own, scored, missed)
	results = play(results, rival, missed, scored)
	slices.SortFunc(results, func(a, b team) int {
		return cmp.Or(b.points-a.points, b.difference-a.difference, b.scored-a.scored, strings.Compare(a.name, b.name))
	})

	return results[0].name == own || results[1].name == own
}

func main() {
	teams := []team{}

	for range 5 {
		words := shared.ReadWords()
		one, _ := strconv.Atoi(words[2][:1])
		other, _ := strconv.Atoi(words[2][2:])
		teams = play(teams, words[0], one, other)
		teams = play(teams, words[1], other, one)
	}

	rival := ""

	for _, other := range teams {
		if other.games == 2 && other.name != own {
			rival = other.name
		}
	}

	for difference := 1; difference <= 60; difference++ {
		for missed := 0; missed <= 60; missed++ {
			if isEnough(teams, rival, missed+difference, missed) {
				fmt.Printf("%d:%d\n", missed+difference, missed)

				return
			}
		}
	}

	fmt.Println("IMPOSSIBLE")
}
