package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
	"unicode"
)

func main() {
	word := shared.ReadText()
	upper := 0

	for _, letter := range word {
		if unicode.IsUpper(letter) {
			upper++
		}
	}
	if 2*upper > len(word) {
		fmt.Println(strings.ToUpper(word))
	} else {
		fmt.Println(strings.ToLower(word))
	}
}
