package main

import (
	"algorithms/shared"
	"fmt"
)

func painted(rows, columns, layer int) int {
	height := rows - 2*layer
	width := columns - 2*layer

	if height > 0 && width > 0 {
		return (height*width + 1) / 2
	}

	return 0
}

func main() {
	rows, columns := shared.ReadPair()
	times := shared.ReadInt()
	fmt.Println(painted(rows, columns, times-1) - painted(rows, columns, times))
}
