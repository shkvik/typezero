package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	steps, multiple := shared.ReadPair()
	moves := ((steps+1)/2 + multiple - 1) / multiple * multiple

	if moves > steps {
		moves = -1
	}

	fmt.Println(moves)
}
