package main

import (
	"algorithms/shared"
	"fmt"
)

func beats(one, other string) bool {
	return one == "[]" && other == "()" || one == "()" && other == "8<" || one == "8<" && other == "[]"
}

func main() {
	first, second := shared.ReadText(), shared.ReadText()
	score := 0

	for place := 0; place < len(first); place += 2 {
		one, other := first[place:place+2], second[place:place+2]

		if beats(one, other) {
			score++
		}
		if beats(other, one) {
			score--
		}
	}

	switch {
	case score == 0:
		fmt.Println("TIE")
	case score > 0:
		fmt.Println("TEAM 1 WINS")
	default:
		fmt.Println("TEAM 2 WINS")
	}
}
