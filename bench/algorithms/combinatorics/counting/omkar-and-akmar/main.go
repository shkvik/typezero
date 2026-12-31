package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	cells := shared.ReadInt()
	factorials := shared.NewFactorials(cells, modulo)
	games := 0

	for empty := cells % 2; 2*empty <= cells; empty += 2 {
		letters := cells - empty
		share := cells * shared.Power(letters, modulo-2, modulo) % modulo
		places := share * factorials.Choose(letters, empty) % modulo
		games = (games + 2*(places*factorials.Of(letters)%modulo)) % modulo
	}

	fmt.Println(games)
}
