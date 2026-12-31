package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

// mark puts "!" on the free cells of a part of the field; false if there are none.
func mark(field [][]byte, row, column, size int) bool {
	hasPlace := false

	for _, line := range field[row : row+size] {
		for index := column; index < column+size; index++ {
			if line[index] == '.' {
				line[index] = '!'
				hasPlace = true
			}
		}
	}

	return hasPlace
}

func main() {
	field := [][]byte{}

	for len(field) < 9 {
		line := strings.ReplaceAll(shared.ReadText(), " ", "")

		if line != "" {
			field = append(field, []byte(line))
		}
	}

	x, y := shared.ReadPair()

	if !mark(field, (x-1)%3*3, (y-1)%3*3, 3) {
		mark(field, 0, 0, 9)
	}

	for index, line := range field {
		if index%3 == 0 && index > 0 {
			fmt.Println()
		}

		fmt.Printf("%s %s %s\n", line[:3], line[3:6], line[6:])
	}
}
