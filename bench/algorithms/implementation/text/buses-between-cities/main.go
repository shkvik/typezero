package main

import (
	"algorithms/shared"
	"fmt"
	"strconv"
)

func main() {
	_, travel := shared.ReadPair()
	step, back := shared.ReadPair()
	clock := shared.ReadText()
	hours, _ := strconv.Atoi(clock[:2])
	minutes, _ := strconv.Atoi(clock[3:])
	start := hours*60 + minutes
	met := 0

	for time := 300; time < 1440; time += step {
		if time < start+travel && time+back > start {
			met++
		}
	}

	fmt.Println(met)
}
