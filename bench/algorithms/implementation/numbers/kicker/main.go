package main

import (
	"algorithms/shared"
	"fmt"
)

type team struct{ defence, attack int }

func (t team) beats(other team) bool {
	return t.defence > other.attack && t.attack > other.defence
}

func readTeams() (one, other team) {
	one.defence, other.attack = shared.ReadPair()
	other.defence, one.attack = shared.ReadPair()

	return one, other
}

func main() {
	a, b := readTeams()
	c, d := readTeams()

	switch {
	case a.beats(c) && a.beats(d) || b.beats(c) && b.beats(d):
		fmt.Println("Team 1")
	case (c.beats(a) || d.beats(a)) && (c.beats(b) || d.beats(b)):
		fmt.Println("Team 2")
	default:
		fmt.Println("Draw")
	}
}
