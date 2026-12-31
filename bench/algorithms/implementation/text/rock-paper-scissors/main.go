package main

import (
	"algorithms/shared"
	"fmt"
)

func beats(one, other string) bool {
	return one == "rock" && other == "scissors" || one == "scissors" && other == "paper" || one == "paper" && other == "rock"
}

func main() {
	f, m, s := shared.ReadText(), shared.ReadText(), shared.ReadText()

	switch {
	case beats(f, m) && beats(f, s):
		fmt.Println("F")
	case beats(m, f) && beats(m, s):
		fmt.Println("M")
	case beats(s, f) && beats(s, m):
		fmt.Println("S")
	default:
		fmt.Println("?")
	}
}
