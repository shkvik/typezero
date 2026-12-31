package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

const block = 840

func main() {
	limit := shared.ReadInt()
	// The most whole blocks of one weight that are left for each sum of the others.
	most := slices.Repeat([]int{-1}, block*8+1)
	most[0] = 0

	for index, count := range shared.ReadInts() {
		weight := index + 1
		whole := block / weight
		next := slices.Repeat([]int{-1}, len(most))

		for sum, blocks := range most {
			if blocks < 0 {
				continue
			}

			for taken := range min(whole, count+1) {
				place := sum + taken*weight
				next[place] = max(next[place], blocks+(count-taken)/whole)
			}
		}

		most = next
	}

	best := 0

	for sum, blocks := range most {
		if blocks >= 0 && sum <= limit {
			best = max(best, sum+min(blocks, (limit-sum)/block)*block)
		}
	}

	fmt.Println(best)
}
