package main

import (
	"algorithms/shared"
	"bytes"
	"fmt"
	"strings"
)

func main() {
	shared.ReadInt()
	brackets := shared.ReadText()
	level, deepest := 0, 0

	for _, bracket := range brackets {
		if bracket == '[' {
			level++
		} else {
			level--
		}

		deepest = max(deepest, level)
	}

	last := 2 * deepest
	field := make([][]byte, last+1)

	for row := range field {
		field[row] = bytes.Repeat([]byte{' '}, 4*len(brackets))
	}

	column := 0

	for index, bracket := range brackets {
		side := column + 1

		if bracket == ']' {
			level--
			side = column - 1
		}

		for row := level; row <= last-level; row++ {
			field[row][column] = '|'
		}

		for _, row := range []int{level, last - level} {
			field[row][column] = '+'
			field[row][side] = '-'
		}
		if bracket == '[' {
			level++
		}
		if bracket == '[' && brackets[index+1] == ']' {
			column += 4
		} else {
			column++
		}
	}

	for _, line := range field {
		fmt.Println(strings.TrimRight(string(line), " "))
	}
}
