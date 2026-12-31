package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

const far = 1_000_000_000_000
const levels = 41

func newCosts(rows, columns int) [][]int {
	costs := make([][]int, rows)

	for row := range costs {
		costs[row] = slices.Repeat([]int{far}, columns)
	}

	return costs
}

func product(one, other [][]int) [][]int {
	result := newCosts(levels, levels)

	for from, row := range one {
		for middle, start := range row {
			if start >= far {
				continue
			}

			for to, own := range other[middle] {
				result[from][to] = min(result[from][to], start+own)
			}
		}
	}

	return result
}

// period gives the least price of a line of brackets that goes from one level to another.
func period(opened, closed []int) [][]int {
	result := newCosts(levels, levels+len(opened)+1)

	for from := range result {
		result[from][from] = 0

		for place, up := range opened {
			next := slices.Repeat([]int{far}, len(result[from]))

			for level, cost := range result[from] {
				if level+1 < len(next) {
					next[level+1] = min(next[level+1], cost+up)
				}
				if level > 0 {
					next[level-1] = min(next[level-1], cost+closed[place])
				}
			}

			result[from] = next
		}

		result[from] = result[from][:levels]
	}

	return result
}

func main() {
	_, repeats := shared.ReadPair()
	opened, closed := shared.ReadInts(), shared.ReadInts()
	square, result := period(opened, closed), newCosts(levels, levels)

	for level := range result {
		result[level][level] = 0
	}

	for left := repeats; left > 0; left /= 2 {
		if left%2 == 1 {
			result = product(result, square)
		}

		square = product(square, square)
	}

	fmt.Println(result[0][0])
}
