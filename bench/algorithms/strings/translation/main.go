package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

func main() {
	word, other := []byte(shared.ReadText()), []byte(shared.ReadText())
	slices.Reverse(other)

	if slices.Equal(word, other) {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
