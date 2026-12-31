package main

import (
	"algorithms/shared"
	"fmt"
	"math"
)

func smallest(value, fours, sevens, least int) int {
	best := math.MaxInt

	if fours == sevens && value >= least {
		best = value
	}
	if fours < 5 {
		best = min(best, smallest(value*10+4, fours+1, sevens, least))
	}
	if sevens < 5 {
		best = min(best, smallest(value*10+7, fours, sevens+1, least))
	}

	return best
}

func main() {
	fmt.Println(smallest(0, 0, 0, shared.ReadInt()))
}
