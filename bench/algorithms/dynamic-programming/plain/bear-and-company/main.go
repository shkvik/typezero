package main

import (
	"algorithms/shared"
	"fmt"
	"math"
	"strings"
)

type state struct {
	used     [3]int
	isAfterV bool
}

type word struct {
	// kinds are the places of the letters V, K and all the others.
	kinds [3][]int
	known map[state]int
}

// movesTo gives the letters that a letter has to pass to come right after the used ones.
func (w *word) movesTo(used [3]int, kind int) int {
	place, moves := w.kinds[kind][used[kind]], 0

	for other, places := range w.kinds {
		for _, own := range places[used[other]:] {
			if own < place {
				moves++
			}
		}
	}

	return moves
}

func (w *word) cheapest(now state) int {
	if ready, isKnown := w.known[now]; isKnown {
		return ready
	}

	best, isDone := math.MaxInt/2, true

	for kind, places := range w.kinds {
		if now.used[kind] == len(places) {
			continue
		}

		isDone = false

		if kind == 1 && now.isAfterV {
			continue
		}

		next := state{now.used, kind == 0}
		next.used[kind]++
		best = min(best, w.movesTo(now.used, kind)+w.cheapest(next))
	}
	if isDone {
		best = 0
	}

	w.known[now] = best

	return best
}

func main() {
	shared.ReadInt()
	own := word{known: map[state]int{}}

	for index, letter := range shared.ReadText() {
		kind := strings.IndexRune("VK", letter)

		if kind < 0 {
			kind = 2
		}

		own.kinds[kind] = append(own.kinds[kind], index)
	}

	fmt.Println(own.cheapest(state{}))
}
