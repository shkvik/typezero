package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	word := shared.ReadText()
	rest := word[1:]

	if rest != strings.ToUpper(rest) {
		fmt.Println(word)

		return
	}

	first := word[:1]

	if first == strings.ToUpper(first) {
		first = strings.ToLower(first)
	} else {
		first = strings.ToUpper(first)
	}

	fmt.Println(first + strings.ToLower(rest))
}
