package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	slope, height := shared.ReadPair()
	best := 0

	for y := 0; y <= height; y++ {
		x := slope * (height - y)
		best = max(best, (x+1)*(y+1)*(x+y)/2)
	}

	fmt.Println(best)
}
