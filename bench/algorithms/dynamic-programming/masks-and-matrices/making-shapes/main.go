package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 998_244_353

func over(bit, limit, before int) int {
	switch {
	case bit == limit:
		return before
	case bit > limit:
		return 1
	}

	return 0
}

func main() {
	count, side := shared.ReadPair()
	// The sums of each set of vectors: to the right, to the left, up and down.
	sums := [][4]int{{}}

	for range count {
		x, y := shared.ReadPair()

		for _, sum := range sums {
			sums = append(sums, [4]int{sum[0] + max(0, x), sum[1] + max(0, -x), sum[2] + max(0, y), sum[3] + max(0, -y)})
		}
	}

	all := sums[len(sums)-1]
	b, c, d := all[1]+1, all[2]+1, all[3]+1
	ways := make([]int, (all[0]+1)*b*c*d*4)
	ways[0] = 1

	for place := range 30 {
		limit := side >> place & 1
		next := make([]int, len(ways))

		for cell, own := range ways {
			if own == 0 {
				continue
			}

			right, left, up, down := cell/4/d/c/b, cell/4/d/c%b, cell/4/d%c, cell/4%d

			for _, sum := range sums {
				r, l, u, w := right+sum[0], left+sum[1], up+sum[2], down+sum[3]

				if r%2 != l%2 || u%2 != w%2 {
					continue
				}

				wide, high := over(r%2, limit, cell%4/2), over(u%2, limit, cell%2)
				goal := (((r/2*b+l/2)*c+u/2)*d+w/2)*4 + wide*2 + high
				next[goal] = (next[goal] + own) % modulo
			}
		}

		ways = next
	}

	fmt.Println((ways[0] + modulo - 1) % modulo)
}
