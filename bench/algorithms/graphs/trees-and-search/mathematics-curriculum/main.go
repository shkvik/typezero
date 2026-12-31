package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	limits := shared.ReadInts()
	size, depth, wanted, modulo := limits[0], limits[1], limits[2], limits[3]
	width := size/2 + 2

	if wanted >= width {
		fmt.Println(0)

		return
	}

	choose := make([][]int, size+1)
	ways := make([][]int, size+1)

	for row := range choose {
		choose[row], ways[row] = make([]int, size+1), make([]int, width)
		choose[row][0] = 1 % modulo

		for taken := 1; taken <= row; taken++ {
			choose[row][taken] = (choose[row-1][taken-1] + choose[row-1][taken]) % modulo
		}
	}

	// The orders of so many numbers, by the numbers on the level.
	factorial := 1 % modulo
	ways[0][0] = factorial

	for length := 1; length <= size; length++ {
		factorial = factorial * length % modulo
		ways[length][1] = factorial
	}

	for level := 2; level <= depth; level++ {
		next := make([][]int, size+1)
		next[0] = make([]int, width)
		next[0][0] = 1 % modulo

		for length := 1; length <= size; length++ {
			row := make([]int, width)

			for left := range length {
				right := length - 1 - left

				for some := range (left+1)/2 + 1 {
					first := ways[left][some] * choose[length-1][left] % modulo

					if first == 0 {
						continue
					}

					for other := range min((right+1)/2, width-1-some) + 1 {
						row[some+other] += first * ways[right][other] % modulo
					}
				}
			}

			for count := range row {
				row[count] %= modulo
			}

			next[length] = row
		}

		ways = next
	}

	fmt.Println(ways[size][wanted])
}
