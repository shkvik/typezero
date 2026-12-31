package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	height, width, moves := shared.ReadTriple()
	factorials := shared.NewFactorials(1000, modulo)
	fmt.Println(factorials.Choose(height-1, 2*moves) * factorials.Choose(width-1, 2*moves) % modulo)
}
