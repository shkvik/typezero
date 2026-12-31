package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func main() {
	rows, columns := shared.ReadPair()
	factorials := shared.NewFactorials(rows+columns+5, modulo)
	tips := func(height, end int) int {
		left := factorials.Choose(end+height-1, height)

		return left * factorials.Choose(columns-end+height-1, height-1) % modulo
	}

	part := func(width, height int) int {
		own := factorials.Choose(width+height-1, height)

		return own * factorials.Choose(width+rows-height-1, rows-height-1) % modulo
	}

	total := 0

	for height := 1; height < rows; height++ {
		sum := 0

		for start := 2; start <= columns; start++ {
			sum = (sum + tips(height, start-1)) % modulo
			total = (total + sum*tips(rows-height, columns-start+1)) % modulo
		}
	}

	for border := 1; border < columns; border++ {
		sum := 0

		for height := 2; height < rows; height++ {
			sum = (sum + part(columns-border, rows-height+1)) % modulo
			total = (total + part(border, height)*sum) % modulo
		}
	}

	fmt.Println(2 * total % modulo)
}
