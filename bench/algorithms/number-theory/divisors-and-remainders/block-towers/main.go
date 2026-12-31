package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	twos, threes := shared.ReadPair()
	height := 0

	for height/2 < twos || height/3 < threes || height/2+height/3-height/6 < twos+threes {
		height++
	}

	fmt.Println(height)
}
