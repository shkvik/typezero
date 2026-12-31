package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	rows, columns, moves := shared.ReadTriple()

	if moves < rows {
		fmt.Println(moves+1, 1)

		return
	}

	line := (moves - rows) / (columns - 1)
	place := (moves - rows) % (columns - 1)

	if line%2 == 0 {
		fmt.Println(rows-line, place+2)
	} else {
		fmt.Println(rows-line, columns-place)
	}
}
