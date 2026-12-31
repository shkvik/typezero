package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	radius, height := shared.ReadPair()
	rest, balloons := height%radius, height/radius*2+1

	if 2*rest >= radius {
		balloons++
	}
	if 4*rest*rest >= 3*radius*radius {
		balloons++
	}

	fmt.Println(balloons)
}
