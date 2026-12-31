package main

import (
	"algorithms/shared"
	"fmt"
	"unicode"
)

func main() {
	shared.ReadText()
	most := 0
	letters := map[rune]bool{}

	for _, letter := range shared.ReadText() {
		if unicode.IsLower(letter) {
			letters[letter] = true
		} else {
			clear(letters)
		}

		most = max(most, len(letters))
	}

	fmt.Println(most)
}
