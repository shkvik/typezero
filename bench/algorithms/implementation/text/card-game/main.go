package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func rank(card string) int {
	return strings.IndexByte("6789TJQKA", card[0])
}

func main() {
	trump := shared.ReadText()
	cards := shared.ReadWords()
	first, second := cards[0], cards[1]
	beats := first[1:] == trump

	if first[1] == second[1] {
		beats = rank(first) > rank(second)
	}
	if beats {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
