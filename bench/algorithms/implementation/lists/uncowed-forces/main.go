package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	minutes, wrong := shared.ReadInts(), shared.ReadInts()
	good, bad := shared.ReadPair()
	score := 100*good - 50*bad

	for index, minute := range minutes {
		points := 500 * (index + 1)
		score += max(3*points/10, points-minute*points/250-50*wrong[index])
	}

	fmt.Println(score)
}
