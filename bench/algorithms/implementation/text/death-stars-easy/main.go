package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func readMap(size int) []string {
	rows := make([]string, size)

	for row := range rows {
		rows[row] = shared.ReadText()
	}

	return rows
}

func turned(rows []string) []string {
	result := make([]string, len(rows))

	for column := range result {
		for row := len(rows) - 1; row >= 0; row-- {
			result[column] += rows[row][column : column+1]
		}
	}

	return result
}

func main() {
	size := shared.ReadInt()
	first, second := readMap(size), readMap(size)
	flipped := slices.Clone(second)
	slices.Reverse(flipped)
	isSame := false

	for range 4 {
		isSame = isSame || slices.Equal(first, second) || slices.Equal(first, flipped)
		first = turned(first)
	}
	if isSame {
		fmt.Println("Yes")
	} else {
		fmt.Println("No")
	}
}
