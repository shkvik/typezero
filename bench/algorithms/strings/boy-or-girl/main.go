package main

import (
	"algorithms/shared"
	"fmt"
)

func main() {
	letters := map[rune]bool{}

	for _, letter := range shared.ReadText() {
		letters[letter] = true
	}
	if len(letters)%2 == 0 {
		fmt.Println("CHAT WITH HER!")
	} else {
		fmt.Println("IGNORE HIM!")
	}
}
