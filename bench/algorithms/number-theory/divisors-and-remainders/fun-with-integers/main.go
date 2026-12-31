package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	limit := shared.ReadInt()
	score := 0

	for factor := 2; 2*factor <= limit; factor++ {
		score += factor * (limit/factor - 1)
	}

	fmt.Println(4 * score)
}
