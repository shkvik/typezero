package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func main() {
	students := shared.ReadInt()
	single := 0

	for _, limit := range shared.ReadInts() {
		if limit == 1 {
			single++
		}
	}

	before, ways := 1, 1

	for count := 2; count <= single; count++ {
		before, ways = ways, (ways+(count-1)*before)%modulo
	}

	for count := single + 1; count <= students; count++ {
		ways = ways * count % modulo
	}

	fmt.Println(ways)
}
