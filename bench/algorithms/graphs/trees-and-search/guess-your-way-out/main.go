package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	height, exit := shared.ReadPair()
	visited, direction := 0, 0

	for level := height; level > 0; level-- {
		if (exit-1)>>(level-1)&1 == direction {
			visited++
			direction = 1 - direction
		} else {
			visited += 1 << level
		}
	}

	fmt.Println(visited)
}
