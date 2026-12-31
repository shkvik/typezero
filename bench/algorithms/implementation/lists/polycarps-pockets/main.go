package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadInt()
	counts := map[int]int{}
	most := 0

	for _, coin := range shared.ReadInts() {
		counts[coin]++
		most = max(most, counts[coin])
	}

	fmt.Println(most)
}
