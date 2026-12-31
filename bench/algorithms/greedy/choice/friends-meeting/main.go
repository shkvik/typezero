package main

import (
	"algorithms/shared"
	"fmt"
)

func tired(steps int) int {
	return steps * (steps + 1) / 2
}

func main() {
	distance := shared.Abs(shared.ReadInt() - shared.ReadInt())
	fmt.Println(tired(distance/2) + tired(distance-distance/2))
}
