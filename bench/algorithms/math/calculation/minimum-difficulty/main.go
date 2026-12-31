package main

import (
	"algorithms/shared"
	"fmt"
	"math"
	"slices"
)

func main() {
	shared.ReadInt()
	holds := shared.ReadInts()
	best := math.MaxInt

	for removed := 1; removed+1 < len(holds); removed++ {
		kept := slices.Concat(holds[:removed], holds[removed+1:])
		difficulty := 0

		for index := 1; index < len(kept); index++ {
			difficulty = max(difficulty, kept[index]-kept[index-1])
		}

		best = min(best, difficulty)
	}

	fmt.Println(best)
}
