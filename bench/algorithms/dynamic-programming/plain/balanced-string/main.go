package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
	"strings"
)

func main() {
	text := shared.ReadText()
	noughts := strings.Count(text, "0")
	goal := noughts * (len(text) - noughts) / 2
	// The changed letters by the count of noughts and by the pairs of a nought before a one.
	newCosts := func() [][]int {
		costs := make([][]int, noughts+1)

		for count := range costs {
			costs[count] = slices.Repeat([]int{1000}, goal+1)
		}

		return costs
	}

	costs := newCosts()
	costs[0][0] = 0

	for _, bit := range text {
		next := newCosts()
		own := int(bit - '0')

		for count, row := range costs {
			for pairs, cost := range row {
				if count < noughts {
					next[count+1][pairs] = min(next[count+1][pairs], cost+own)
				}
				if pairs+count <= goal {
					next[count][pairs+count] = min(next[count][pairs+count], cost+1-own)
				}
			}
		}

		costs = next
	}

	fmt.Println(costs[noughts][goal] / 2)
}
