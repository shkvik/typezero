package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	letters := map[rune]int{}

	for _, letter := range shared.ReadText() {
		letters[letter]++
	}

	isPossible := true

	for _, letter := range shared.ReadText() {
		if letter != ' ' {
			letters[letter]--
			isPossible = isPossible && letters[letter] >= 0
		}
	}
	if isPossible {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
