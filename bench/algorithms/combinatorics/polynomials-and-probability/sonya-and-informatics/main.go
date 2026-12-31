package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func newMatrix(size int) [][]int {
	matrix := make([][]int, size)

	for row := range matrix {
		matrix[row] = make([]int, size)
	}

	return matrix
}

func product(one, other [][]int) [][]int {
	result := newMatrix(len(one))

	for row, values := range one {
		for middle, value := range values {
			for column, own := range other[middle] {
				result[row][column] = (result[row][column] + value*own) % modulo
			}
		}
	}

	return result
}

func main() {
	size, steps := shared.ReadPair()
	numbers := shared.ReadInts()
	ones := shared.Sum(numbers)
	noughts := size - ones
	most := min(noughts, ones)
	all := size * (size - 1) / 2
	share := shared.Power(all, modulo-2, modulo)
	// The chances to go from one number of wrong ones to another.
	square, result := newMatrix(most+1), newMatrix(most+1)

	for wrong := range square {
		worse, better := (noughts-wrong)*(ones-wrong), wrong*wrong
		result[wrong][wrong] = 1
		square[wrong][wrong] = (all - worse - better) * share % modulo

		if wrong < most {
			square[wrong][wrong+1] = worse * share % modulo
		}
		if wrong > 0 {
			square[wrong][wrong-1] = better * share % modulo
		}
	}

	for left := steps; left > 0; left /= 2 {
		if left%2 == 1 {
			result = product(result, square)
		}

		square = product(square, square)
	}

	fmt.Println(result[shared.Sum(numbers[:noughts])][0])
}
