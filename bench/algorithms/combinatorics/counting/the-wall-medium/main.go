package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_003

func main() {
	bricks, width := shared.ReadPair()
	walls := shared.NewFactorials(bricks+width, modulo).Choose(bricks+width, width)
	fmt.Println((walls + modulo - 1) % modulo)
}
