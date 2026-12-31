package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	board := [8]string{}

	for row := range board {
		board[row] = shared.ReadText()
	}

	hasStatue := func(row, column int) bool {
		return row >= 0 && board[row][column] == 'S'
	}

	places := map[[2]int]bool{{7, 0}: true}

	for turn := range 8 {
		next := map[[2]int]bool{}

		for place := range places {
			for row := max(0, place[0]-1); row <= min(7, place[0]+1); row++ {
				for column := max(0, place[1]-1); column <= min(7, place[1]+1); column++ {
					if !hasStatue(row-turn, column) && !hasStatue(row-turn-1, column) {
						next[[2]int{row, column}] = true
					}
				}
			}
		}

		places = next
	}
	if len(places) > 0 {
		fmt.Println("WIN")
	} else {
		fmt.Println("LOSE")
	}
}
