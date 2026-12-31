package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func product(one, other [][]int) [][]int {
	result := make([][]int, len(one))

	for row, line := range one {
		result[row] = make([]int, len(other))

		for middle, value := range line {
			if value == 0 {
				continue
			}

			for column, own := range other[middle] {
				result[row][column] = (result[row][column] + value*own) % modulo
			}
		}
	}

	return result
}

// ways to paint the lines across a column, if some of its squares have both sides painted.
func ways(both, height int) int {
	free, painted := 0, 1

	for row := range height {
		if both>>row&1 == 1 {
			free, painted = free+painted, free
		} else {
			free, painted = free+painted, free+painted
		}
		if row == height-1 {
			free = 0
		}
	}

	return painted
}

func main() {
	counts := []int{1}

	for index, width := range shared.ReadInts() {
		size := 2 << index
		row, square := [][]int{make([]int, size)}, make([][]int, size)

		for mask, count := range counts {
			row[0][mask|size/2] = count
		}

		for left := range square {
			square[left] = make([]int, size)

			for right := range size {
				square[left][right] = ways(left&right, index+1)
			}
		}

		for rest := width; rest > 0; rest /= 2 {
			if rest%2 == 1 {
				row = product(row, square)
			}
			if rest > 1 {
				square = product(square, square)
			}
		}

		counts = row[0]
	}

	fmt.Println(counts[len(counts)-1])
}
