package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strings"
)

func main() {
	rows, columns := shared.ReadPair()
	cake := make([]string, rows)

	for row := range cake {
		cake[row] = shared.ReadText()
	}

	cells := 0

	for _, line := range cake {
		for column := range columns {
			hasBerry := func(other string) bool { return other[column] == 'S' }

			if !strings.Contains(line, "S") || !slices.ContainsFunc(cake, hasBerry) {
				cells++
			}
		}
	}

	fmt.Println(cells)
}
