package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	x, y := shared.ReadPair()
	squared, radius := x*x+y*y, 0

	for (radius+1)*(radius+1) <= squared {
		radius++
	}
	if radius*radius == squared || (x*y > 0) == (radius%2 == 0) {
		fmt.Println("black")
	} else {
		fmt.Println("white")
	}
}
