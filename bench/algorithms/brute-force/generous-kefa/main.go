package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	_, friends := shared.ReadPair()
	counts := map[rune]int{}
	most := 0

	for _, color := range shared.ReadText() {
		counts[color]++
		most = max(most, counts[color])
	}
	if most <= friends {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
