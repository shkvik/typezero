package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

type outcome int

const (
	loses outcome = iota
	wins
	draws
)

type state struct {
	boxes, items int
}

type game struct {
	limit int
	known map[state]outcome
}

// isOver says if there are too many ways to put the items into the boxes.
func (g game) isOver(now state) bool {
	ways := 1

	for range now.items {
		ways *= now.boxes

		if ways >= g.limit {
			return true
		}
	}

	return false
}

func (g game) play(now state) outcome {
	if now.boxes == 1 && g.isOver(state{2, now.items}) {
		return draws
	}
	if now.items == 1 && g.isOver(state{now.boxes, 2}) {
		return outcome((g.limit - now.boxes - 1) % 2)
	}
	if ready, isKnown := g.known[now]; isKnown {
		return ready
	}

	results := []outcome{}

	for _, next := range []state{{now.boxes + 1, now.items}, {now.boxes, now.items + 1}} {
		if !g.isOver(next) {
			results = append(results, g.play(next))
		}
	}

	result := loses

	if slices.Contains(results, loses) {
		result = wins
	} else if slices.Contains(results, draws) {
		result = draws
	}

	g.known[now] = result

	return result
}

func main() {
	boxes, items, limit := shared.ReadTriple()
	result := game{limit, map[state]outcome{}}.play(state{boxes, items})
	fmt.Println([]string{"Stas", "Masha", "Missing"}[result])
}
