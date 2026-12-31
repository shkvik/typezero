package main

import (
	"algorithms/shared"
	"fmt"
)

func isLucky(score, place int) bool {
	value := score / 50 % 475

	for range 25 {
		value = (value*96 + 42) % 475

		if value+26 == place {
			return true
		}
	}

	return false
}

func main() {
	place, points, enough := shared.ReadTriple()
	score := points % 50

	for score < enough || !isLucky(score, place) {
		score += 50
	}

	fmt.Println(max(0, (score-points+50)/100))
}
