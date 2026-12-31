package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

// counts are the ways to find each part of the text in a string, and in how many ways a string can be taken at all.
type counts struct {
	cells [][]int
	ways  int
}

func newCounts(size, ways int) counts {
	cells := make([][]int, size)

	for row := range cells {
		cells[row] = make([]int, size)
	}

	return counts{cells, ways}
}

func single(text string, digit byte) counts {
	result := newCounts(len(text), 2)

	for place := range len(text) {
		if text[place] == digit {
			result.cells[place][place] = 1
		}
	}

	return result
}

func joined(left, right counts) counts {
	size := len(left.cells)
	result := newCounts(size, left.ways*right.ways%modulo)

	for from := range size {
		for to := from; to < size; to++ {
			after, before := 1, 1

			if to == size-1 {
				after = right.ways
			}
			if from == 0 {
				before = left.ways
			}

			sum := (left.cells[from][to]*after + right.cells[from][to]*before) % modulo

			for middle := from; middle < to; middle++ {
				sum += left.cells[from][middle] * right.cells[middle+1][to] % modulo
			}

			result.cells[from][to] = sum % modulo
		}
	}

	return result
}

func main() {
	size, last := shared.ReadPair()
	text := shared.ReadText()
	now, next := single(text, '0'), single(text, '1')

	for range last {
		now, next = next, joined(next, now)
	}

	fmt.Println(now.cells[0][size-1])
}
