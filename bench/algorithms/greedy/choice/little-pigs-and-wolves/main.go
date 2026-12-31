package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	rows, columns := shared.ReadPair()
	grid := make([]string, rows)

	for row := range grid {
		grid[row] = shared.ReadText()
	}

	isPig := func(row, column int) bool {
		return row >= 0 && row < rows && column >= 0 && column < columns && grid[row][column] == 'P'
	}

	eaten := 0

	for row := range rows {
		for column := range columns {
			hasPig := isPig(row-1, column) || isPig(row+1, column) || isPig(row, column-1) || isPig(row, column+1)

			if grid[row][column] == 'W' && hasPig {
				eaten++
			}
		}
	}

	fmt.Println(eaten)
}
