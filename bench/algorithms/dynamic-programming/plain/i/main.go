package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

type game struct {
	// owners are the players who have each card.
	owners [36]int
	// known says if the player to move wins (1) or not (2); a suit in a state has 0 before its nine is laid, then how
	// far it goes both ways.
	known [2 * 390_625]int8
}

func (g *game) moves(state, player int) []int {
	found := []int{}

	for suit, step := range []int{1, 25, 625, 15625} {
		own := state / step % 25
		isMine := func(rank int) bool { return g.owners[suit*9+rank] == player }

		if own == 0 {
			if isMine(3) {
				found = append(found, state+step)
			}

			continue
		}

		low, high := (own-1)/6, (own-1)%6

		if low < 3 && isMine(2-low) {
			found = append(found, state+6*step)
		}
		if high < 5 && isMine(4+high) {
			found = append(found, state+step)
		}
	}

	return found
}

func (g *game) wins(state, player, own, other int) bool {
	if other == 0 {
		return false
	}
	if ready := g.known[2*state+player]; ready != 0 {
		return ready == 1
	}

	next := g.moves(state, player)
	isWon := len(next) == 0 && !g.wins(state, 1-player, other, own)

	for _, goal := range next {
		isWon = isWon || !g.wins(goal, 1-player, other, own-1)
	}

	g.known[2*state+player] = 2

	if isWon {
		g.known[2*state+player] = 1
	}

	return isWon
}

func main() {
	own := new(game)

	for card := range own.owners {
		own.owners[card] = 1
	}

	for _, card := range shared.ReadWords() {
		suit, rank := strings.IndexByte("CDSH", card[1]), strings.IndexByte("6789TJQKA", card[0])
		own.owners[suit*9+rank] = 0
	}
	if own.wins(0, 0, 18, 18) {
		fmt.Println("Alice")
	} else {
		fmt.Println("Bob")
	}
}
