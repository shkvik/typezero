package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	numbers := shared.ReadInts()
	rows, columns, questions, x, y := numbers[0], numbers[1], numbers[2], numbers[3], numbers[4]
	order := []int{}

	for row := range rows {
		order = append(order, row)
	}

	for row := rows - 2; row > 0; row-- {
		order = append(order, row)
	}

	period := len(order) * columns
	counts := make([]int, rows*columns)
	left := questions % period

	for _, row := range order {
		for column := range columns {
			counts[row*columns+column] += questions / period

			if left > 0 {
				counts[row*columns+column]++
			}

			left--
		}
	}

	fmt.Println(slices.Max(counts), slices.Min(counts), counts[(x-1)*columns+y-1])
}
