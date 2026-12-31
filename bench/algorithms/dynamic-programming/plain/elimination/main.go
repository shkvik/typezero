package main

import (
	"algorithms/shared"
	"fmt"
	"math"
)

func main() {
	mainRound, additional := shared.ReadPair()
	winners, rounds := shared.ReadPair()
	needed := winners*rounds - shared.ReadInt()
	best := math.MaxInt

	for count := 0; count <= rounds; count++ {
		best = min(best, count*mainRound+max(0, needed-count*winners)*additional)
	}

	fmt.Println(best)
}
