package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func pointsFor(scores, times []int, speed int) int {
	points, passed := 0, 0

	for problem, score := range scores {
		passed += times[problem]
		points += max(0, score-speed*passed)
	}

	return points
}

func main() {
	_, speed := shared.ReadPair()
	scores, times := shared.ReadInts(), shared.ReadInts()
	limak := pointsFor(scores, times, speed)
	slices.Reverse(scores)
	slices.Reverse(times)
	radewoosh := pointsFor(scores, times, speed)

	switch {
	case limak == radewoosh:
		fmt.Println("Tie")
	case limak > radewoosh:
		fmt.Println("Limak")
	default:
		fmt.Println("Radewoosh")
	}
}
