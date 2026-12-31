package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	shared.ReadText()
	var result strings.Builder
	isVowel := false

	for _, letter := range shared.ReadText() {
		own := strings.ContainsRune("aeiouy", letter)

		if !own || !isVowel {
			result.WriteRune(letter)
		}

		isVowel = own
	}

	fmt.Println(result.String())
}
