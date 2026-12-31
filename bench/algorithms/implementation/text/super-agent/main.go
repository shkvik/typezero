package main

import (
	"algorithms/shared"
	"bytes"
	"fmt"
	"slices"
)

func main() {
	keys := []byte(shared.ReadText() + shared.ReadText() + shared.ReadText())
	backwards := slices.Clone(keys)
	slices.Reverse(backwards)

	if bytes.Equal(keys, backwards) {
		fmt.Println("YES")
	} else {
		fmt.Println("NO")
	}
}
