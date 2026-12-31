package main

import (
	"algorithms/shared"
	"fmt"
)

type sides struct {
	width, height int
}

func readTurns() []sides {
	width, height := shared.ReadPair()

	return []sides{{width, height}, {height, width}}
}

func main() {
	boards, firsts, seconds := readTurns(), readTurns(), readTurns()
	fits := false

	for _, board := range boards {
		for _, one := range firsts {
			for _, other := range seconds {
				fits = fits || one.width+other.width <= board.width && max(one.height, other.height) <= board.height
			}
		}
	}
	if fits {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
