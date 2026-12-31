package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

var turns = [][]int{
	{6, 2, 23, 10, 8, 4, 21, 12},
	{5, 1, 24, 9, 7, 3, 22, 11},
	{5, 13, 21, 17, 6, 14, 22, 18},
	{7, 15, 23, 19, 8, 16, 24, 20},
	{3, 17, 10, 16, 4, 19, 9, 14},
	{2, 13, 11, 20, 1, 15, 12, 18},
}

func isSolved(state []int) bool {
	for index, color := range state {
		if color != state[index-index%4] {
			return false
		}
	}

	return true
}

func turned(colors, turn []int, shift int) []int {
	state := slices.Clone(colors)

	for index, place := range turn {
		start := index - index%4
		state[turn[start+(index+shift)%4]-1] = colors[place-1]
	}

	return state
}

func main() {
	colors := shared.ReadInts()

	for _, turn := range turns {
		if isSolved(turned(colors, turn, 1)) || isSolved(turned(colors, turn, 3)) {
			fmt.Println("YES")

			return
		}
	}

	fmt.Println("NO")
}
