package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	weight, top := shared.ReadPair()
	stones := map[int]int{}

	for range 2 {
		stone, place := shared.ReadPair()
		stones[place] = stone
	}

	for height := top; height > 0; height-- {
		weight = max(0, weight+height-stones[height])
	}

	fmt.Println(weight)
}
