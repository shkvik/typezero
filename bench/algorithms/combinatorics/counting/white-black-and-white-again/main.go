package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_009

func main() {
	days, good, bad := shared.ReadTriple()
	factorials := shared.NewFactorials(5000, modulo)
	ways := 0

	for black := 1; black <= days-2; black++ {
		white := days - black
		first := factorials.Choose(good-1, white-1) * (white - 1) % modulo
		ways = (ways + first*factorials.Choose(bad-1, black-1)) % modulo
	}

	fmt.Println(ways * factorials.Of(good) % modulo * factorials.Of(bad) % modulo)
}
