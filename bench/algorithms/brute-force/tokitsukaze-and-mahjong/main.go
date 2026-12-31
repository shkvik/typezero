package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	counts := map[string]int{}

	for _, tile := range shared.ReadWords() {
		counts[tile]++
	}

	best := 3

	for _, suit := range "mps" {
		for rank := 1; rank <= 9; rank++ {
			best = min(best, 3-counts[fmt.Sprintf("%d%c", rank, suit)])
			missing := 0

			for other := rank; other < rank+3; other++ {
				if counts[fmt.Sprintf("%d%c", other, suit)] == 0 {
					missing++
				}
			}

			best = min(best, missing)
		}
	}

	fmt.Println(best)
}
