package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	friends, items, threshold := shared.ReadTriple()
	likes := make([]int, items)

	for range friends {
		for index, letter := range shared.ReadText() {
			if letter == 'Y' {
				likes[index]++
			}
		}
	}

	bought := 0

	for _, count := range likes {
		if count >= threshold {
			bought++
		}
	}

	fmt.Println(bought)
}
