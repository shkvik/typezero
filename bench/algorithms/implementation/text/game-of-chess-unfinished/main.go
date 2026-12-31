package main

import (
	"algorithms/shared"
	"cmp"
	"fmt"
	"slices"
)

type cell struct{ x, y int }

func isHit(white []cell, rook, goal cell) bool {
	if rook == goal || rook.x != goal.x && rook.y != goal.y {
		return false
	}

	step := cell{cmp.Compare(goal.x, rook.x), cmp.Compare(goal.y, rook.y)}

	for place := (cell{rook.x + step.x, rook.y + step.y}); place != goal; {
		if slices.Contains(white, place) {
			return false
		}

		place = cell{place.x + step.x, place.y + step.y}
	}

	return true
}

func main() {
	cells := []cell{}

	for _, name := range shared.ReadWords() {
		cells = append(cells, cell{int(name[0] - 'a'), int(name[1] - '1')})
	}

	white, king, black := cells[:3], cells[2], cells[3]
	isMate := true

	for x := max(0, black.x-1); x <= min(7, black.x+1); x++ {
		for y := max(0, black.y-1); y <= min(7, black.y+1); y++ {
			goal := cell{x, y}
			isNear := shared.Abs(x-king.x) <= 1 && shared.Abs(y-king.y) <= 1
			isMate = isMate && (isNear || isHit(white, cells[0], goal) || isHit(white, cells[1], goal))
		}
	}
	if isMate {
		fmt.Println("CHECKMATE")
	} else {
		fmt.Println("OTHER")
	}
}
