package main

import (
	"algorithms/shared"
	"bytes"
	"fmt"
	"slices"
)

type place struct {
	word       string
	y, x, down int
}

// crossword takes the words top, left, middle, center, right and low.
func crossword(words []string) string {
	top, left, middle, center, right, low := words[0], words[1], words[2], words[3], words[4], words[5]
	row, column := len(left)-1, len(top)-1

	if len(middle) != column+len(low) || len(center) != row+len(right) {
		return ""
	}

	field := make([][]byte, len(center))

	for index := range field {
		field[index] = bytes.Repeat([]byte{'.'}, len(middle))
	}

	places := []place{
		{top, 0, 0, 0},
		{left, 0, 0, 1},
		{middle, row, 0, 0},
		{center, 0, column, 1},
		{right, row, len(middle) - 1, 1},
		{low, len(center) - 1, column, 0},
	}

	for _, own := range places {
		for index := range own.word {
			cell := &field[own.y+index*own.down][own.x+index*(1-own.down)]

			if *cell != '.' && *cell != own.word[index] {
				return ""
			}

			*cell = own.word[index]
		}
	}

	return string(bytes.Join(field, []byte{'\n'}))
}

func arrange(order, rest []string) (found []string) {
	if len(rest) == 0 {
		if text := crossword(order); text != "" {
			return []string{text}
		}

		return nil
	}

	for index, word := range rest {
		others := slices.Concat(rest[:index], rest[index+1:])
		found = append(found, arrange(append(slices.Clone(order), word), others)...)
	}

	return found
}

func main() {
	words := []string{shared.ReadText(), shared.ReadText(), shared.ReadText(), shared.ReadText(), shared.ReadText(), shared.ReadText()}
	found := arrange(nil, words)

	if len(found) == 0 {
		fmt.Println("Impossible")
	} else {
		fmt.Println(slices.Min(found))
	}
}
