package main

import (
	"algorithms/shared"
	"fmt"
)

func chessmen(rows, columns int) int {
	switch {
	case rows == 1:
		return columns/6*6 + 2*max(0, columns%6-3)
	case rows == 2 && columns == 2:
		return 0
	case rows == 2 && (columns == 3 || columns == 7):
		return 2*columns - 2
	}

	return rows * columns / 2 * 2
}

func main() {
	first, second := shared.ReadPair()
	fmt.Println(chessmen(min(first, second), max(first, second)))
}
