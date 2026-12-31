package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

type matrix [][]int

func one(size int) matrix {
	result := make(matrix, size)

	for row := range result {
		result[row] = make([]int, size)
		result[row][row] = 1
	}

	return result
}

func (m matrix) applied(vector []int) []int {
	result := make([]int, len(vector))

	for row, value := range vector {
		for column, own := range m[row] {
			result[column] = (result[column] + value*own) % modulo
		}
	}

	return result
}

func (m matrix) times(other matrix) matrix {
	result := make(matrix, len(m))

	for row, line := range m {
		result[row] = other.applied(line)
	}

	return result
}

// nextLevel gives the blocks that are longer by the base: each one goes over all the shifts of the shorter ones.
func nextLevel(level []matrix) []matrix {
	base := len(level)
	prefixes, suffixes := []matrix{one(base + 1)}, []matrix{one(base + 1)}

	for index := range base {
		prefixes = append(prefixes, prefixes[index].times(level[index]))
		suffixes = append(suffixes, level[base-1-index].times(suffixes[index]))
	}

	result := make([]matrix, base)

	for shift := range result {
		result[shift] = suffixes[base-shift].times(prefixes[shift])
	}

	return result
}

func main() {
	length, base := shared.ReadPair()
	letters := make([]matrix, base)

	for letter := range letters {
		letters[letter] = one(base + 1)

		for row := range base + 1 {
			letters[letter][row][letter] = 1
		}
	}

	levels, digits := [][]matrix{letters}, []int{}

	for left := length; left > 0; {
		digits = append(digits, left%base)
		left /= base

		if left > 0 {
			levels = append(levels, nextLevel(levels[len(levels)-1]))
		}
	}

	vector := make([]int, base+1)
	vector[base] = 1
	shift := 0

	for level := len(digits) - 1; level >= 0; level-- {
		for digit := range digits[level] {
			vector = levels[level][(shift+digit)%base].applied(vector)
		}

		shift += digits[level]
	}

	fmt.Println(shared.Sum(vector) % modulo)
}
