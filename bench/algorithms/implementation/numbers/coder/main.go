package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	size := shared.ReadInt()
	lines := []string{strings.Repeat("C.", size)[:size], strings.Repeat(".C", size)[:size]}
	fmt.Println((size*size + 1) / 2)

	for row := range size {
		fmt.Println(lines[row%2])
	}
}
