package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	_, jump := shared.ReadPair()
	cells := shared.ReadText()
	one, other := strings.Index(cells, "G"), strings.Index(cells, "T")
	place, to := min(one, other), max(one, other)

	for place < to && cells[place] != '#' {
		place += jump
	}
	if place == to {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
