package main

import (
	"algorithms/shared"
	"fmt"
	"math"
)

func main() {
	numbers := shared.ReadInts()
	have, one, two, three := numbers[0], numbers[1], numbers[2], numbers[3]
	best := math.MaxInt

	for a := range 4 {
		for b := range 4 {
			for c := range 4 {
				if (have+a+2*b+3*c)%4 == 0 {
					best = min(best, a*one+b*two+c*three)
				}
			}
		}
	}

	fmt.Println(best)
}
