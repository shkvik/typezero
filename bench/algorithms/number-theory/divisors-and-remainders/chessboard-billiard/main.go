package main

import (
	"algorithms/shared"
	"fmt"
)

func common(a, b int) int {
	if b == 0 {
		return a
	}

	return common(b, a%b)
}

func main() {
	rows, columns := shared.ReadPair()
	fmt.Println(common(rows-1, columns-1) + 1)
}
