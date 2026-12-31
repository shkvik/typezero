package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

type matrix [3][3]int

// product works modulo one less than the prime, because these are powers of the numbers.
func product(one, other matrix) matrix {
	var result matrix

	for row := range 3 {
		for column := range 3 {
			for middle := range 3 {
				result[row][column] += one[row][middle] * other[middle][column] % (modulo - 1)
			}

			result[row][column] %= modulo - 1
		}
	}

	return result
}

func main() {
	numbers := shared.ReadInts()
	index, base := numbers[0], numbers[4]
	square := matrix{{1, 1, 1}, {1, 0, 0}, {0, 1, 0}}
	result := matrix{{1, 0, 0}, {0, 1, 0}, {0, 0, 1}}

	for left := index - 3; left > 0; left /= 2 {
		if left%2 == 1 {
			result = product(result, square)
		}

		square = product(square, square)
	}

	answer := shared.Power(shared.Power(base, index%(modulo-1), modulo), modulo-2, modulo)

	for place := range 3 {
		start := numbers[3-place] % modulo * shared.Power(base, 3-place, modulo) % modulo
		answer = answer * shared.Power(start, result[0][place], modulo) % modulo
	}

	fmt.Println(answer)
}
