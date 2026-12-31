package main

import (
	"algorithms/shared"
	"bytes"
	"fmt"
	"slices"
	"strconv"
)

func main() {
	words := shared.ReadWords()
	digits := []byte(words[0])
	left, _ := strconv.Atoi(words[1])

	for place := range digits {
		reach := digits[place:min(len(digits), place+left+1)]
		best := slices.Max(reach)
		offset := bytes.IndexByte(reach, best)
		copy(reach[1:offset+1], reach[:offset])
		reach[0] = best
		left -= offset
	}

	fmt.Println(string(digits))
}
