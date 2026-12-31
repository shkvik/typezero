package main

import (
	"algorithms/shared"
	"fmt"
)

func largest(first, second, cuts int) int {
	along := min(cuts, first-1)
	rest := cuts - along

	if rest > second-1 {
		return -1
	}

	return first / (along + 1) * (second / (rest + 1))
}

func main() {
	rows, columns, cuts := shared.ReadTriple()
	fmt.Println(max(largest(rows, columns, cuts), largest(columns, rows, cuts)))
}
