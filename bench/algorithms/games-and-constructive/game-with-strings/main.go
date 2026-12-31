package main

import (
	"algorithms/shared"
	"cmp"
	"fmt"
)

type state struct {
	diagonal, mask int
}

type game struct {
	// letters have for each diagonal and each letter the set of rows where the letter stands.
	letters []map[rune]int
	known   map[state]int
}

func valueOf(letter rune) int {
	switch letter {
	case 'a':
		return 1
	case 'b':
		return -1
	}

	return 0
}

// best gives the best score that is still to come, if the word can end now in any of the rows.
func (g *game) best(now state) int {
	if now.diagonal+1 == len(g.letters) {
		return 0
	}
	if known, isKnown := g.known[now]; isKnown {
		return known
	}

	isFirst, isFound, best := now.diagonal%2 == 1, false, 0

	for letter, places := range g.letters[now.diagonal+1] {
		next := places & (now.mask | now.mask<<1)

		if next == 0 {
			continue
		}

		value := valueOf(letter) + g.best(state{now.diagonal + 1, next})

		if !isFound || isFirst && value > best || !isFirst && value < best {
			isFound, best = true, value
		}
	}

	g.known[now] = best

	return best
}

func main() {
	size := shared.ReadInt()
	own := game{make([]map[rune]int, 2*size-1), map[state]int{}}

	for diagonal := range own.letters {
		own.letters[diagonal] = map[rune]int{}
	}

	score := 0

	for row := range size {
		for column, letter := range shared.ReadText() {
			own.letters[row+column][letter] |= 1 << row

			if row+column == 0 {
				score = valueOf(letter)
			}
		}
	}

	score += own.best(state{0, 1})
	fmt.Println([]string{"SECOND", "DRAW", "FIRST"}[cmp.Compare(score, 0)+1])
}
