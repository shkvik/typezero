package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	first, second := shared.ReadPair()
	pairs := 0

	for x := 1; x <= first; x++ {
		pairs += (second + x%5) / 5
	}

	fmt.Println(pairs)
}
