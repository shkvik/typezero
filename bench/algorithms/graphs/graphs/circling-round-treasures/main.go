package main

import (
	"algorithms/shared"
	"fmt"
	"slices"
)

const bomb = -1_000_000_000

type thing struct {
	row, column, kind int
}

func main() {
	rows, columns := shared.ReadPair()
	field := make([]string, rows)
	things := []thing{}
	startRow, startColumn := 0, 0
	prices := []int{bomb}

	for row := range field {
		field[row] = shared.ReadText()

		for column, letter := range field[row] {
			switch {
			case letter == 'B':
				things = append(things, thing{row, column, 0})
			case letter >= '1' && letter <= '8':
				things = append(things, thing{row, column, int(letter - '0')})
			case letter == 'S':
				startRow, startColumn = row, column
			}
		}
	}

	for _, own := range things {
		if own.kind > 0 {
			prices = append(prices, shared.ReadInt())
		}
	}

	masks := 1 << len(things)
	// Which things have a ray to the right that a step down from this cell crosses.
	crossed := func(row, column int) int {
		mask := 0

		for index, own := range things {
			if own.row == row && own.column < column {
				mask |= 1 << index
			}
		}

		return mask
	}

	steps := slices.Repeat([]int{-1}, rows*columns*masks)
	first := (startRow*columns + startColumn) * masks
	queue := []int{first}
	steps[first] = 0

	for head := 0; head < len(queue); head++ {
		state := queue[head]
		place, mask := state/masks, state%masks
		row, column := place/columns, place%columns

		for _, step := range [][2]int{{0, 1}, {1, 0}, {0, -1}, {-1, 0}} {
			nextRow, nextColumn := row+step[0], column+step[1]

			if nextRow < 0 || nextRow >= rows || nextColumn < 0 || nextColumn >= columns {
				continue
			}
			if letter := field[nextRow][nextColumn]; letter != '.' && letter != 'S' {
				continue
			}

			change := 0

			if nextRow != row {
				change = crossed(min(row, nextRow), column)
			}

			next := (nextRow*columns+nextColumn)*masks + (mask ^ change)

			if steps[next] < 0 {
				steps[next] = steps[state] + 1
				queue = append(queue, next)
			}
		}
	}

	best := 0

	for mask := range masks {
		if steps[first+mask] < 0 {
			continue
		}

		value := -steps[first+mask]

		for index, own := range things {
			if mask>>index&1 == 1 {
				value += prices[own.kind]
			}
		}

		best = max(best, value)
	}

	fmt.Println(best)
}
