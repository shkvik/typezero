package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	size, x, y := shared.ReadTriple()
	period := x + y
	full := 1<<max(x, y) - 1
	blocked := 1<<(x-1) | 1<<(y-1)
	// The best set of a period by the last numbers of it; -1 if it can not be.
	best, next := make([]int, full+1), make([]int, full+1)

	for mask := range best {
		best[mask] = -1
	}

	best[0] = 0

	for place := range period {
		gain := size / period

		if place < size%period {
			gain++
		}

		for mask := range next {
			next[mask] = -1
		}

		for mask, value := range best {
			if value < 0 {
				continue
			}

			moved := mask << 1 & full
			next[moved] = max(next[moved], value)

			if mask&blocked == 0 {
				next[moved|1] = max(next[moved|1], value+gain)
			}
		}

		best, next = next, best
	}

	fmt.Println(slices.Max(best))
}
