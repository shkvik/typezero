package main

import (
	"algorithms/shared"
	"fmt"
	"math"
	"slices"
)

func main() {
	students, _ := shared.ReadPair()
	puzzles := shared.ReadInts()
	slices.Sort(puzzles)
	best := math.MaxInt

	for start := 0; start+students <= len(puzzles); start++ {
		best = min(best, puzzles[start+students-1]-puzzles[start])
	}

	fmt.Println(best)
}
