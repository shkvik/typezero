package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	numbers := shared.ReadInts()
	points, minutes := numbers[0], numbers[1]
	possible := points == 0

	for first := range minutes {
		one := numbers[2] - first*numbers[4]
		possible = possible || one == points

		for second := range minutes {
			other := numbers[3] - second*numbers[5]
			possible = possible || other == points || one+other == points
		}
	}
	if possible {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
