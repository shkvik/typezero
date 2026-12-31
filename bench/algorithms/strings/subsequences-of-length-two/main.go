package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strings"
)

func main() {
	size, moves := shared.ReadPair()
	text, pair := shared.ReadText(), shared.ReadText()
	first, second := pair[0], pair[1]

	if first == second {
		count := min(size, strings.Count(text, pair[:1])+moves)
		fmt.Println(count * (count - 1) / 2)

		return
	}

	newStates := func() [][]int {
		states := make([][]int, moves+2)

		for used := range states {
			states[used] = slices.Repeat([]int{-1}, size+2)
		}

		return states
	}

	states := newStates()
	states[0][0] = 0

	for index := range text {
		next := newStates()
		toFirst, toSecond := 1, 1

		if text[index] == first {
			toFirst = 0
		}
		if text[index] == second {
			toSecond = 0
		}

		for used := range moves + 1 {
			for firsts, own := range states[used] {
				if own < 0 {
					continue
				}

				next[used][firsts] = max(next[used][firsts], own)
				next[used+toFirst][firsts+1] = max(next[used+toFirst][firsts+1], own)
				next[used+toSecond][firsts] = max(next[used+toSecond][firsts], own+firsts)
			}
		}

		states = next
	}

	best := 0

	for _, line := range states[:moves+1] {
		best = max(best, slices.Max(line))
	}

	fmt.Println(best)
}
