package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	size, rest := shared.ReadPair()
	ways := []int{1, 1}

	for length := 2; length <= size; length++ {
		ways = append(ways, ways[length-1]+ways[length-2])
	}

	for place := 1; place <= size; place++ {
		still := ways[size-place]

		if rest <= still {
			fmt.Print(place, " ")
			continue
		}

		rest -= still
		fmt.Print(place+1, " ", place, " ")
		place++
	}
}
