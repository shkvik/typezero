package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	size := shared.ReadInt()
	ways := shared.NewFactorials(2*size, modulo).Choose(2*size-1, size)
	fmt.Println((2*ways - size + modulo) % modulo)
}
