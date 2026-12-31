package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	moves, candies := shared.ReadPair()
	puts := 1

	for puts*(puts+1)/2-(moves-puts) < candies {
		puts++
	}

	fmt.Println(moves - puts)
}
