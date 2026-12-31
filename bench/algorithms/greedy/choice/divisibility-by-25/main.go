package main

import (
	"algorithms/shared"
	"bytes"
	"fmt"
	"math"
	"slices"
)

func movesFor(text, ending string) int {
	digits := []byte(text)
	moves := 0

	for index := 1; index >= 0; index-- {
		place := len(digits) - 2 + index
		from := bytes.LastIndexByte(digits[:max(0, place+1)], ending[index])

		if from < 0 {
			return math.MaxInt
		}

		digits = slices.Insert(slices.Delete(digits, from, from+1), place, ending[index])
		moves += place - from
	}

	lead := slices.IndexFunc(digits, func(digit byte) bool { return digit != '0' })

	if lead < 0 {
		return math.MaxInt
	}

	first := digits[lead]
	digits = slices.Insert(slices.Delete(digits, lead, lead+1), 0, first)

	if !bytes.HasSuffix(digits, []byte(ending)) {
		return math.MaxInt
	}

	return moves + lead
}

func main() {
	text := shared.ReadText()
	best := min(movesFor(text, "00"), movesFor(text, "25"), movesFor(text, "50"), movesFor(text, "75"))

	if best == math.MaxInt {
		best = -1
	}

	fmt.Println(best)
}
