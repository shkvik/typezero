package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	width, height, rings := shared.ReadTriple()
	cells := 0

	for ring := range rings {
		cells += 2*(width+height-8*ring) - 4
	}

	fmt.Println(cells)
}
