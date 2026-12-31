package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	moves := shared.ReadInt()
	states := shared.NewFactorials(2*moves+2, modulo).Choose(2*moves+2, moves+1)
	fmt.Println((states + modulo - 1) % modulo)
}
