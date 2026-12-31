package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	weights := map[rune]int{'Q': 9, 'R': 5, 'B': 3, 'N': 3, 'P': 1, 'q': -9, 'r': -5, 'b': -3, 'n': -3, 'p': -1}
	balance := 0

	for range 8 {
		for _, piece := range shared.ReadText() {
			balance += weights[piece]
		}
	}

	switch {
	case balance > 0:
		fmt.Println("White")
	case balance < 0:
		fmt.Println("Black")
	default:
		fmt.Println("Draw")
	}
}
