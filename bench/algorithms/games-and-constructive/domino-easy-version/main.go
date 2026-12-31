package main

import (
	"algorithms/shared"
	"fmt"
)

func isPossible(rows, columns, across int) bool {
	if rows%2 == 1 {
		rest := across - columns/2

		return rest >= 0 && rest%2 == 0
	}
	if columns%2 == 1 {
		return isPossible(columns, rows, rows*columns/2-across)
	}

	return across%2 == 0
}

func main() {
	for range shared.ReadInt() {
		if isPossible(shared.ReadTriple()) {
			fmt.Println("YES")
		} else {
			fmt.Println("NO")
		}
	}
}
