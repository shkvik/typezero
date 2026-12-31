package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	size := 0

	for _, command := range shared.ReadText() {
		size = (size*16 + strings.IndexRune("><+-.,[]", command) + 8) % 1_000_003
	}

	fmt.Println(size)
}
