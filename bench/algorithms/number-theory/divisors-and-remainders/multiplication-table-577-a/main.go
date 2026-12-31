package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	size, value := shared.ReadPair()
	cells := 0

	for row := 1; row <= size; row++ {
		if value%row == 0 && value/row <= size {
			cells++
		}
	}

	fmt.Println(cells)
}
