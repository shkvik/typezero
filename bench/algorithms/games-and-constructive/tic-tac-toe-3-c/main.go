package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strings"
)

var lines = [][3]int{{0, 1, 2}, {3, 4, 5}, {6, 7, 8}, {0, 3, 6}, {1, 4, 7}, {2, 5, 8}, {0, 4, 8}, {2, 4, 6}}

func hasLine(grid string, mark byte) bool {
	return slices.ContainsFunc(lines, func(line [3]int) bool {
		return grid[line[0]] == mark && grid[line[1]] == mark && grid[line[2]] == mark
	})
}

func main() {
	grid := shared.ReadText() + shared.ReadText() + shared.ReadText()
	crosses, noughts := strings.Count(grid, "X"), strings.Count(grid, "0")
	isFirst, isSecond := hasLine(grid, 'X'), hasLine(grid, '0')
	lead := crosses - noughts

	switch {
	case lead < 0 || lead > 1 || isFirst && lead == 0 || isSecond && lead == 1:
		fmt.Println("illegal")
	case isFirst:
		fmt.Println("the first player won")
	case isSecond:
		fmt.Println("the second player won")
	case crosses+noughts == 9:
		fmt.Println("draw")
	case lead == 0:
		fmt.Println("first")
	default:
		fmt.Println("second")
	}
}
