package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	size, left := shared.ReadPair()
	matrix := make([][]int, size)

	for row := range matrix {
		matrix[row] = make([]int, size)
	}

	for row := range size {
		for column := row; column < size; column++ {
			price := 2

			if row == column {
				price = 1
			}
			if left >= price {
				matrix[row][column], matrix[column][row] = 1, 1
				left -= price
			}
		}
	}
	if left > 0 {
		fmt.Println(-1)

		return
	}

	for _, line := range matrix {
		fmt.Println(strings.Trim(fmt.Sprint(line), "[]"))
	}
}
