package main

import (
	"algorithms/shared"
	"fmt"
)

const modulo = 1_000_000_007

func inverse(value int) int {
	return shared.Power(value, modulo-2, modulo)
}

func main() {
	numbers := shared.ReadInts()
	radius, chances := numbers[0], numbers[1:]
	width := 2*radius + 1
	sum := 0

	for _, weight := range chances {
		sum += weight
	}

	share := inverse(sum)

	for index := range chances {
		chances[index] = chances[index] * share % modulo
	}

	places := make([]int, width*width)
	cells := []int{}

	for cell := range places {
		x, y := cell/width-radius, cell%width-radius
		places[cell] = -1

		if x*x+y*y <= radius*radius {
			places[cell] = len(cells)
			cells = append(cells, cell)
		}
	}

	size := len(cells)
	band := width + 1
	rows := make([][]int, size)
	free := make([]int, size)

	for row, cell := range cells {
		x, y := cell/width, cell%width
		goals := []int{-1, -1, -1, -1}

		if x > 0 {
			goals[0] = places[cell-width]
		}
		if y > 0 {
			goals[1] = places[cell-1]
		}
		if x+1 < width {
			goals[2] = places[cell+width]
		}
		if y+1 < width {
			goals[3] = places[cell+1]
		}

		free[row] = 1
		rows[row] = make([]int, 2*band+1)
		rows[row][band] = 1

		for index, goal := range goals {
			if goal >= 0 {
				rows[row][band+goal-row] = modulo - chances[index]
			}
		}
	}

	for row, own := range rows {
		pivot := inverse(own[band])

		for below := row + 1; below <= row+band && below < size; below++ {
			other := rows[below]
			shift := band + row - below

			if other[shift] == 0 {
				continue
			}

			factor := modulo - other[shift]*pivot%modulo

			for step := 0; step <= band; step++ {
				if own[band+step] != 0 {
					other[shift+step] = (other[shift+step] + factor*own[band+step]) % modulo
				}
			}

			free[below] = (free[below] + factor*free[row]) % modulo
		}
	}

	values := make([]int, size)

	for row := size - 1; row >= 0; row-- {
		rest := free[row]

		for step := 1; step <= band && row+step < size; step++ {
			rest = (rest + (modulo-rows[row][band+step])*values[row+step]) % modulo
		}

		values[row] = rest * inverse(rows[row][band]) % modulo
	}

	fmt.Println(values[places[radius*width+radius]])
}
