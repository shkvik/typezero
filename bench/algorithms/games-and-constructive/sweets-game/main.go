package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

type cell struct {
	x, z int
}

// movesAlong gives all the sets of neighbours in the lines of one direction.
func movesAlong(cells []cell, line func(cell) int) []int {
	lines := map[int][]int{}

	for index, own := range cells {
		lines[line(own)] = append(lines[line(own)], index)
	}

	moves := []int{}

	for _, places := range lines {
		for from := range places {
			own := 0

			for _, place := range places[from:] {
				own |= 1 << place
				moves = append(moves, own)
			}
		}
	}

	return moves
}

func main() {
	cells, start := []cell{}, 0

	for z := -2; z <= 2; z++ {
		for index, word := range shared.ReadWords() {
			if word == "O" {
				start |= 1 << len(cells)
			}

			cells = append(cells, cell{max(-2, -2-z) + index, z})
		}
	}

	moves := movesAlong(cells, func(own cell) int { return own.z })
	moves = append(moves, movesAlong(cells, func(own cell) int { return own.x })...)
	moves = append(moves, movesAlong(cells, func(own cell) int { return own.x + own.z })...)
	slices.Sort(moves)
	moves = slices.Compact(moves)
	wins := make([]bool, start+1)

	for mask := range wins {
		for _, own := range moves {
			if mask&own == own && !wins[mask^own] {
				wins[mask] = true
				break
			}
		}
	}
	if wins[start] {
		fmt.Println("Karlsson")
	} else {
		fmt.Println("Lillebror")
	}
}
