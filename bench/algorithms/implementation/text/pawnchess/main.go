package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	rows := make([]string, 8)

	for row := range rows {
		rows[row] = shared.ReadText()
	}

	white, black := 8, 8

	for column := range 8 {
		isPawn := func(row string) bool { return row[column] != '.' }
		first := slices.IndexFunc(rows, isPawn)

		if first < 0 {
			continue
		}

		last := 7

		for !isPawn(rows[last]) {
			last--
		}
		if rows[first][column] == 'W' {
			white = min(white, first)
		}
		if rows[last][column] == 'B' {
			black = min(black, 7-last)
		}
	}
	if white <= black {
		fmt.Println("A")
	} else {
		fmt.Println("B")
	}
}
