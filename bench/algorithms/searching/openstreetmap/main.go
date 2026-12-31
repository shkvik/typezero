package main

import (
	"algorithms/shared"
	"fmt"
)

type item struct{ place, value int }

// window gives the smallest value among the last "width" ones.
type window struct {
	width  int
	values []item
}

func (w *window) push(place, value int) int {
	last := len(w.values)

	for last > 0 && w.values[last-1].value >= value {
		last--
	}

	w.values = append(w.values[:last], item{place, value})

	if w.values[0].place+w.width <= place {
		w.values = w.values[1:]
	}

	return w.values[0].value
}

func main() {
	sizes, numbers := shared.ReadInts(), shared.ReadInts()
	rows, columns, height, width := sizes[0], sizes[1], sizes[2], sizes[3]
	value, x, y, z := numbers[0], numbers[1], numbers[2], numbers[3]
	wide := columns - width + 1
	least := make([]int, rows*wide)
	buffer := make([]item, 0, rows+columns)

	for row := range rows {
		line := window{width, buffer[:0]}

		for column := range columns {
			own := line.push(column, value)

			if column >= width-1 {
				least[row*wide+column-width+1] = own
			}

			value = (value*x + y) % z
		}
	}

	total := 0

	for column := range wide {
		line := window{height, buffer[:0]}

		for row := range rows {
			own := line.push(row, least[row*wide+column])

			if row >= height-1 {
				total += own
			}
		}
	}

	fmt.Println(total)
}
