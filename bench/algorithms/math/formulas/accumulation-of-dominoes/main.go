package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	rows, columns := shared.ReadPair()

	if columns == 1 {
		fmt.Println(rows - 1)
	} else {
		fmt.Println(rows * (columns - 1))
	}
}
