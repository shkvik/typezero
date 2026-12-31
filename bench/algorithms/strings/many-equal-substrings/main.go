package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	size, count := shared.ReadPair()
	text := shared.ReadText()
	border := size - 1

	for text[:border] != text[size-border:] {
		border--
	}

	fmt.Println(text + strings.Repeat(text[border:], count-1))
}
