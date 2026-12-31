package main

import (
	"algorithms/shared"
	"bytes"
	"fmt"
	"slices"
)

// tiling has a frame around the cells, so that every cell has four neighbors.
type tiling [][]byte

func (t tiling) smallest(row, column int, hasLeft bool) byte {
	near := []byte{t[row-1][column], t[row][column+1]}

	if hasLeft {
		near = append(near, t[row][column-1])
	}

	letter := byte('A')

	for slices.Contains(near, letter) {
		letter++
	}

	return letter
}

func (t tiling) paintSquare(row, column int) {
	letter := t.smallest(row, column, true)
	size := 1

	for t[row+size][column] == ' ' && t[row][column+size] == ' ' && t.smallest(row, column+size, false) == letter {
		size++
	}

	for down := row; down < row+size; down++ {
		for right := column; right < column+size; right++ {
			t[down][right] = letter
		}
	}
}

func main() {
	rows, columns := shared.ReadPair()
	cells := make(tiling, rows+2)

	for row := range cells {
		cells[row] = bytes.Repeat([]byte{'#'}, columns+2)

		if row >= 1 && row <= rows {
			copy(cells[row][1:], bytes.Repeat([]byte{' '}, columns))
		}
	}

	for row := 1; row <= rows; row++ {
		for column := 1; column <= columns; column++ {
			if cells[row][column] == ' ' {
				cells.paintSquare(row, column)
			}
		}

		fmt.Println(string(cells[row][1 : columns+1]))
	}
}
