package main

import (
	"algorithms/shared"
	"fmt"
	"strings"
)

func main() {
	text, part := shared.ReadText(), shared.ReadText()
	size := len(part)
	starts, ends := make([]int, size), make([]int, size)
	place := 0

	for index := range size {
		place += strings.IndexByte(text[place:], part[index]) + 1
		starts[index] = place
	}

	place = len(text)

	for index := size - 1; index >= 0; index-- {
		place = strings.LastIndexByte(text[:place], part[index])
		ends[index] = place
	}

	best := max(ends[0], len(text)-starts[size-1])

	for index := 1; index < size; index++ {
		best = max(best, ends[index]-starts[index-1])
	}

	fmt.Println(best)
}
