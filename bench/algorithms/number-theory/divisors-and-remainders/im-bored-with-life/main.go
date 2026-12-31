package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	first, second := shared.ReadPair()
	product := 1

	for factor := 2; factor <= min(first, second); factor++ {
		product *= factor
	}

	fmt.Println(product)
}
