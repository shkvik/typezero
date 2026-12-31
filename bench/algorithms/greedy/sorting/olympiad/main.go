package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	shared.ReadInt()
	scores := map[int]bool{}

	for _, score := range shared.ReadInts() {
		if score > 0 {
			scores[score] = true
		}
	}

	fmt.Println(len(scores))
}
