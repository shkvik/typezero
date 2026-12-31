package main

import (
	"algorithms/shared"
	"fmt"
)

// isLosing says if the player to move loses with two piles: each row and each diagonal has one such place.
func isLosing(first, second int) bool {
	columns, diagonals := map[int]bool{}, map[int]bool{}

	for row := 0; ; row++ {
		column := 0

		for columns[column] || diagonals[row-column] {
			column++
		}
		if row == first {
			return column == second
		}

		columns[column], diagonals[row-column] = true, true
	}
}

func main() {
	count := shared.ReadInt()
	piles := shared.ReadInts()
	xor := 0

	for _, pile := range piles {
		xor ^= pile
	}

	isFirst := xor != 0

	if count == 2 {
		isFirst = !isLosing(piles[0], piles[1])
	}
	if isFirst {
		fmt.Println("BitLGM")
	} else {
		fmt.Println("BitAryo")
	}
}
