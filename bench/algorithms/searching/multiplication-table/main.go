package main

import (
	"algorithms/shared"
	"fmt"
)

func notAbove(rows, columns, value int) int {
	count := 0

	for row := 1; row <= rows; row++ {
		count += min(columns, value/row)
	}

	return count
}

func main() {
	rows, columns, place := shared.ReadTriple()
	low, high := 1, rows*columns

	for low < high {
		middle := (low + high) / 2

		if notAbove(rows, columns, middle) >= place {
			high = middle
		} else {
			low = middle + 1
		}
	}

	fmt.Println(low)
}
