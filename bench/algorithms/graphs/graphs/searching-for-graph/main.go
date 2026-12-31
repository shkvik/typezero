package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	for range shared.ReadInt() {
		vertices, extra := shared.ReadPair()
		edges := 2*vertices + extra

		for first := 1; first <= vertices; first++ {
			for second := first + 1; second <= vertices && edges > 0; second++ {
				fmt.Println(first, second)
				edges--
			}
		}
	}
}
