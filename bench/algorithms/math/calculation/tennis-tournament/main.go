package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	players, bottles, towels := shared.ReadTriple()
	fmt.Println((players-1)*(2*bottles+1), players*towels)
}
