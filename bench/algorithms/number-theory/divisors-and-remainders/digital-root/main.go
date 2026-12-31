package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	most := shared.ReadInt()
	var counts [10]int

	for number := range most {
		counts[number%9+1]++
	}

	mistakes := 0

	for a := 1; a <= 9; a++ {
		for b := 1; b <= 9; b++ {
			mistakes += counts[a] * counts[b] * counts[(a*b-1)%9+1]
		}
	}

	for factor := 1; factor <= most; factor++ {
		mistakes -= most / factor
	}

	fmt.Println(mistakes)
}
