package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	text := []byte(strings.ToLower(shared.ReadText()))
	count := shared.ReadInt()

	for index, letter := range text {
		if int(letter-'a') < count {
			text[index] = letter - 'a' + 'A'
		}
	}

	fmt.Println(string(text))
}
