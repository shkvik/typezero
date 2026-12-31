package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	rows, columns := shared.ReadPair()
	shapes := make([][]int, rows+1)
	shapes[0] = make([]int, columns+1)

	for height := 1; height <= rows; height++ {
		shapes[height] = make([]int, columns+1)
		sum, double := 0, 0

		for width := 2; width <= columns; width++ {
			sum = (sum + shapes[height-1][width]) % modulo
			double = (double + sum) % modulo
			shapes[height][width] = (double + 1) % modulo
		}
	}

	total := 0

	for row := 1; row <= rows; row++ {
		for width := 2; width <= columns; width++ {
			below := shapes[rows-row+1][width] - shapes[rows-row][width] + modulo
			own := shapes[row][width] * (below % modulo) % modulo
			total = (total + own*(columns-width+1)) % modulo
		}
	}

	fmt.Println(total)
}
