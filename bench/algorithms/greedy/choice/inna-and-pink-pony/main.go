package main

import (
	"algorithms/shared"
	"fmt"
	"math"
)

func main() {
	numbers := shared.ReadInts()
	n, m, i, j, a, b := numbers[0], numbers[1], numbers[2], numbers[3], numbers[4], numbers[5]
	best := math.MaxInt

	if (i == 1 || i == n) && (j == 1 || j == m) {
		best = 0
	} else if a < n && b < m {
		for _, rows := range []int{i - 1, n - i} {
			for _, columns := range []int{j - 1, m - j} {
				if rows%a == 0 && columns%b == 0 && rows/a%2 == columns/b%2 {
					best = min(best, max(rows/a, columns/b))
				}
			}
		}
	}
	if best == math.MaxInt {
		fmt.Println("Poor Inna and pony!")
	} else {
		fmt.Println(best)
	}
}
