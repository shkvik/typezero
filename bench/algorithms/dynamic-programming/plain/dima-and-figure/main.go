package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

// table can also keep sums, so any rectangle of values is taken at once.
type table [][]int

func newTable(size int) table {
	result := make(table, size)

	for row := range result {
		result[row] = make([]int, size)
	}

	return result
}

func (t table) sums() table {
	result := newTable(len(t))

	for left := 1; left < len(t); left++ {
		line := 0

		for right := 1; right < len(t); right++ {
			line += t[left][right]
			result[left][right] = (result[left-1][right] + line) % modulo
		}
	}

	return result
}

func (t table) of(left1, left2, right1, right2 int) int {
	if left1 > left2 || right1 > right2 {
		return 0
	}

	low, high := t[left1-1], t[left2]

	return high[right2] - high[right1-1] - low[right2] + low[right1-1]
}

func main() {
	rows, columns := shared.ReadPair()
	// The figures that end with a segment: both sides may still go apart, only one of them, or none.
	var tables [4]table

	for index := range tables {
		tables[index] = newTable(columns + 2)
	}

	total := 0

	for range rows {
		both, left, right, none := tables[0].sums(), tables[1].sums(), tables[2].sums(), tables[3].sums()

		for l := 1; l <= columns; l++ {
			for r := l; r <= columns; r++ {
				own := [4]int{
					1 + both.of(l, r, l, r),
					left.of(1, l, l, r) + both.of(1, l-1, l, r),
					right.of(l, r, r, columns) + both.of(l, r, r+1, columns),
					none.of(1, l, r, columns) + right.of(1, l-1, r, columns) +
						left.of(1, l, r+1, columns) + both.of(1, l-1, r+1, columns),
				}

				for index, ways := range own {
					tables[index][l][r] = (ways%modulo + modulo) % modulo
					total += tables[index][l][r]
				}
			}
		}

		total %= modulo
	}

	fmt.Println(total)
}
