package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	shared.ReadInt()
	letters := map[rune]bool{}

	for _, letter := range strings.ToLower(shared.ReadText()) {
		letters[letter] = true
	}
	if len(letters) == 26 {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
