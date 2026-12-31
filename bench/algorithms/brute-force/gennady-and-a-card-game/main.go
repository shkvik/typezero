package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	table := shared.ReadText()
	canPlay := slices.ContainsFunc(shared.ReadWords(), func(card string) bool {
		return card[0] == table[0] || card[1] == table[1]
	})

	if canPlay {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
