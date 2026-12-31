package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	left, guests := shared.ReadPair()
	counts := map[int]int{}

	for _, kind := range shared.ReadInts() {
		counts[kind]++
	}

	dishes := 0

	for _, count := range counts {
		dishes = max(dishes, (count+guests-1)/guests)
	}

	fmt.Println(len(counts)*dishes*guests - left)
}
