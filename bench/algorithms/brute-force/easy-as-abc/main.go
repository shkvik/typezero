package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func isNear(one, other int) bool {
	return one != other && shared.Abs(one/3-other/3) <= 1 && shared.Abs(one%3-other%3) <= 1
}

func main() {
	grid := shared.ReadText() + shared.ReadText() + shared.ReadText()
	words := []string{}

	for i := range grid {
		for j := range grid {
			for k := range grid {
				if isNear(i, j) && isNear(j, k) && i != k {
					words = append(words, string([]byte{grid[i], grid[j], grid[k]}))
				}
			}
		}
	}

	fmt.Println(slices.Min(words))
}
