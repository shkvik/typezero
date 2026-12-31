package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	friends := [6][6]bool{}

	for range shared.ReadInt() {
		first, second := shared.ReadPair()
		friends[first][second] = true
		friends[second][first] = true
	}

	hasTrio := false

	for a := 1; a <= 5; a++ {
		for b := a + 1; b <= 5; b++ {
			for c := b + 1; c <= 5; c++ {
				hasTrio = hasTrio || friends[a][b] == friends[b][c] && friends[b][c] == friends[a][c]
			}
		}
	}
	if hasTrio {
		fmt.Println("WIN")
	} else {
		fmt.Println("FAIL")
	}
}
