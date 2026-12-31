package main

import (
	"algorithms/shared"
	"fmt"
)

type game struct {
	cards []string
	seen  map[[4]int]bool
}

func (g *game) fits(first, second int) bool {
	return g.cards[first][0] == g.cards[second][0] || g.cards[first][1] == g.cards[second][1]
}

// isPossible knows that only the tops of the last three piles can differ from the cards that lay there.
func (g *game) isPossible(piles, last, middle, third int) bool {
	if piles == 1 {
		return true
	}

	key := [4]int{piles, last, middle, third}

	if g.seen[key] {
		return false
	}

	g.seen[key] = true
	fourth := max(0, piles-4)

	if g.fits(last, middle) && g.isPossible(piles-1, last, third, fourth) {
		return true
	}

	return piles > 3 && g.fits(last, fourth) && g.isPossible(piles-1, middle, third, last)
}

func main() {
	count := shared.ReadInt()
	all := &game{shared.ReadWords(), map[[4]int]bool{}}

	if all.isPossible(count, count-1, max(0, count-2), max(0, count-3)) {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
