package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadInt()
	var counts [6]int

	for _, mark := range shared.ReadInts() {
		counts[mark]++
	}

	for _, mark := range shared.ReadInts() {
		counts[mark]--
	}

	moves := 0

	for _, difference := range counts {
		if difference%2 != 0 {
			fmt.Println(-1)

			return
		}

		moves += shared.Abs(difference) / 2
	}

	fmt.Println(moves / 2)
}
