package main

import (
	"algorithms/shared"
	"fmt"
	"math"
)

func main() {
	shared.ReadInt()
	letters := shared.ReadText()
	best := math.MaxInt

	for start := 0; start+4 <= len(letters); start++ {
		steps := 0

		for index := range 4 {
			distance := shared.Abs(int(letters[start+index]) - int("ACTG"[index]))
			steps += min(distance, 26-distance)
		}

		best = min(best, steps)
	}

	fmt.Println(best)
}
