package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007
const size = 9

type matrix [size][size]int

func product(one, other matrix) matrix {
	var result matrix

	for row := range size {
		for column := range size {
			for middle := range size {
				result[row][column] = (result[row][column] + one[row][middle]*other[middle][column]) % modulo
			}
		}
	}

	return result
}

// step moves the last pair of stripes to the next one; the last state sums up all the lengths.
func step() matrix {
	pairs := []string{"WB", "BW", "WR", "RW", "YB", "BY", "YR", "RY"}
	var result matrix
	result[8][8] = 1

	for from, pair := range pairs {
		result[from][8] = 1

		for to, next := range pairs {
			line := pair + next[1:]

			if pair[1] == next[0] && line != "BWR" && line != "RWB" {
				result[from][to] = 1
			}
		}
	}

	return result
}

func flags(most int) int {
	if most <= 1 {
		return most * 4
	}

	square := step()
	var result matrix

	for index := range size {
		result[index][index] = 1
	}

	for left := most - 1; left > 0; left /= 2 {
		if left%2 == 1 {
			result = product(result, square)
		}

		square = product(square, square)
	}

	total := 4

	for _, row := range result[:8] {
		total += row[8]
	}

	return total % modulo
}

func different(most int) int {
	return (flags(most) + flags((most+1)/2)) % modulo * ((modulo + 1) / 2) % modulo
}

func main() {
	from, to := shared.ReadPair()
	fmt.Println((different(to) - different(from-1) + modulo) % modulo)
}
