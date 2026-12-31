package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	counts := map[int]int{}
	most := 0

	for _, length := range shared.ReadInts() {
		counts[length]++
		most = max(most, counts[length])
	}

	switch {
	case most < 4:
		fmt.Println("Alien")
	case most == 6 || most == 4 && len(counts) == 2:
		fmt.Println("Elephant")
	default:
		fmt.Println("Bear")
	}
}
