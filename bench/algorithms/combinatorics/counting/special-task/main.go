package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	letters := map[rune]bool{}
	codes := 1

	for index, symbol := range shared.ReadText() {
		ways := 1

		if symbol == '?' {
			ways = 10
		} else if symbol >= 'A' && !letters[symbol] {
			ways = 10 - len(letters)
			letters[symbol] = true
		}
		if index == 0 && ways > 1 {
			ways = 9
		}

		codes *= ways
	}

	fmt.Println(codes)
}
