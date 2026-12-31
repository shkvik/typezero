package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	shared.ReadInt()
	longest, inside := 0, 0

	for index, part := range strings.Split(strings.ReplaceAll(shared.ReadText(), ")", "("), "(") {
		words := strings.Fields(strings.ReplaceAll(part, "_", " "))

		if index%2 == 1 {
			inside += len(words)
			continue
		}

		for _, word := range words {
			longest = max(longest, len(word))
		}
	}

	fmt.Println(longest, inside)
}
