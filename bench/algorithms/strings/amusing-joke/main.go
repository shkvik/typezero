package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func sorted(text string) string {
	letters := []byte(text)
	slices.Sort(letters)

	return string(letters)
}

func main() {
	names := shared.ReadText() + shared.ReadText()

	if sorted(names) == sorted(shared.ReadText()) {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
