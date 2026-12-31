package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func common(a, b int) int {
	if b == 0 {
		return a
	}

	return common(b, a%b)
}

func main() {
	share := shared.Power(100, modulo-2, modulo)

	for range shared.ReadInt() {
		numbers := shared.ReadInts()
		rows, columns, row, column := numbers[0], numbers[1], numbers[2], numbers[3]
		dirtRow, dirtColumn := numbers[4], numbers[5]
		missed := (100 - numbers[6]) * share % modulo
		first, second := 2*(rows-1), 2*(columns-1)
		stepRow, stepColumn := 1, 1
		product, sum := 1, 0

		for range first / common(first, second) * second {
			if row == dirtRow || column == dirtColumn {
				product = product * missed % modulo
			}

			sum = (sum + product) % modulo

			if row+stepRow < 1 || row+stepRow > rows {
				stepRow = -stepRow
			}
			if column+stepColumn < 1 || column+stepColumn > columns {
				stepColumn = -stepColumn
			}

			row += stepRow
			column += stepColumn
		}

		fmt.Println(sum * shared.Power((1-product+modulo)%modulo, modulo-2, modulo) % modulo)
	}
}
